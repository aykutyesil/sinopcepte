package com.sinopcepte.auth;

import static org.assertj.core.api.Assertions.assertThat;

import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;

import org.junit.jupiter.api.Test;

import com.sinopcepte.web.FieldError;

class ProfileDetailsTest {

    @Test
    void normalizeTrimsDropsBlanksAndCaseInsensitiveDuplicates() {
        assertThat(ProfileDetails.normalize(Arrays.asList("  Balık  tutmak ", "", null, "balık tutmak", "İnek", "inek")))
                .containsExactly("Balık tutmak", "İnek");
    }

    @Test
    void nullMeansUnchanged() {
        assertThat(ProfileDetails.normalize(null)).isNull();
        List<FieldError> errors = new ArrayList<>();
        ProfileDetails.validateList("hobbies", null, errors);
        assertThat(errors).isEmpty();
    }

    @Test
    void rejectsTooManyOrTooLongItems() {
        List<FieldError> errors = new ArrayList<>();
        ProfileDetails.validateList("hobbies", List.of("1", "2", "3", "4", "5", "6", "7", "8", "9"), errors);
        ProfileDetails.validateList("likes", List.of("a".repeat(31)), errors);
        ProfileDetails.validateText("school", "o".repeat(81), errors);
        assertThat(errors).extracting(FieldError::field).containsExactly("hobbies", "likes", "school");
    }

    @Test
    void storageRoundTrip() {
        assertThat(ProfileDetails.split(ProfileDetails.join(List.of("Kale", "Deniz")))).containsExactly("Kale", "Deniz");
        assertThat(ProfileDetails.join(List.of())).isNull();
        assertThat(ProfileDetails.split(null)).isEmpty();
    }
}
