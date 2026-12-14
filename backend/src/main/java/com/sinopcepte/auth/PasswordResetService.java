package com.sinopcepte.auth;

import java.time.OffsetDateTime;
import java.util.Optional;
import java.util.UUID;

import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.sinopcepte.web.BadRequestException;
import com.sinopcepte.web.NotFoundException;

@Service
public class PasswordResetService {

    /**
     * Yalnız genel bir mesaj döner. GÜVENLİK: sıfırlama token'ı (ve maskeli e-posta) yanıta ASLA
     * konmaz — bu uç oturumsuz ve CSRF muaftır; token'ı dönmek herkesin herhangi bir hesabı (admin
     * dahil) sıfırlamasına izin veriyordu. Kayıtlı olmayan hesap için de aynı yanıt döner, böylece
     * kullanıcı adı/e-posta varlığı sızmaz. Token yalnız e-postayla (EmailService) iletilir.
     */
    public record ForgotPasswordResponse(String message) {}

    static final String GENERIC_MESSAGE =
        "Bu bilgilerle kayıtlı bir hesap varsa, şifre sıfırlama bağlantısı e-posta adresine gönderildi.";

    private final AppUserRepository userRepo;
    private final PasswordResetTokenRepository tokenRepo;
    private final EmailService emailService;
    private final PasswordEncoder passwordEncoder;

    public PasswordResetService(
        AppUserRepository userRepo,
        PasswordResetTokenRepository tokenRepo,
        EmailService emailService,
        PasswordEncoder passwordEncoder
    ) {
        this.userRepo = userRepo;
        this.tokenRepo = tokenRepo;
        this.emailService = emailService;
        this.passwordEncoder = passwordEncoder;
    }

    @Transactional
    public ForgotPasswordResponse requestReset(String emailOrHandle) {
        if (emailOrHandle == null || emailOrHandle.isBlank()) {
            throw new BadRequestException("E-posta veya kullanıcı adı girilmelidir");
        }

        String clean = emailOrHandle.trim().toLowerCase().replaceAll("^@", "");
        Optional<AppUser> userOpt = userRepo.findByUsername(clean);
        if (userOpt.isEmpty()) {
            userOpt = userRepo.findByEmail(clean);
        }

        if (userOpt.isEmpty()) {
            return new ForgotPasswordResponse(GENERIC_MESSAGE);
        }

        AppUser user = userOpt.get();
        String targetEmail = user.getEmail();
        if (targetEmail == null || targetEmail.isBlank()) {
            // Eğer kullanıcının kayıtlı e-postası yoksa varsayılan test adresi
            targetEmail = user.getUsername() + "@sinopcepte.com";
        }

        String token = UUID.randomUUID().toString();
        OffsetDateTime expiresAt = OffsetDateTime.now().plusHours(1);

        PasswordResetToken resetToken = new PasswordResetToken(token, user.getId(), targetEmail, expiresAt);
        tokenRepo.save(resetToken);

        emailService.sendPasswordResetEmail(targetEmail, user.getUsername(), token);

        return new ForgotPasswordResponse(GENERIC_MESSAGE);
    }

    @Transactional(readOnly = true)
    public boolean validateToken(String token) {
        if (token == null || token.isBlank()) return false;
        Optional<PasswordResetToken> tokenOpt = tokenRepo.findByTokenAndUsedFalse(token.trim());
        return tokenOpt.isPresent() && !tokenOpt.get().isExpired();
    }

    @Transactional
    public void resetPassword(String token, String newPassword) {
        if (token == null || token.isBlank()) {
            throw new BadRequestException("Geçersiz sıfırlama kodu");
        }
        // Kayıt/şifre değiştirme ile aynı kural (UserRules): en az 8 karakter, en fazla 72 bayt.
        if (newPassword == null || newPassword.length() < UserRules.PASSWORD_MIN) {
            throw new BadRequestException("Yeni şifre en az " + UserRules.PASSWORD_MIN + " karakter olmalıdır");
        }
        if (newPassword.getBytes(java.nio.charset.StandardCharsets.UTF_8).length > UserRules.PASSWORD_MAX_BYTES) {
            throw new BadRequestException("Şifre en fazla " + UserRules.PASSWORD_MAX_BYTES + " bayt olabilir");
        }

        PasswordResetToken resetToken = tokenRepo.findByTokenAndUsedFalse(token.trim())
            .orElseThrow(() -> new BadRequestException("Bu sıfırlama bağlantısı geçersiz veya daha önce kullanılmış"));

        if (resetToken.isExpired()) {
            throw new BadRequestException("Sıfırlama bağlantısının 1 saatlik kullanım süresi dolmuş");
        }

        AppUser user = userRepo.findById(resetToken.getUserId())
            .orElseThrow(() -> new NotFoundException("Kullanıcı hesabı bulunamadı"));

        user.setPasswordHash(passwordEncoder.encode(newPassword));
        userRepo.save(user);

        resetToken.setUsed(true);
        tokenRepo.save(resetToken);
    }
}
