package com.sinopcepte.image;

import static org.assertj.core.api.Assertions.assertThat;

import java.nio.charset.StandardCharsets;

import org.junit.jupiter.api.Test;

class ImageSniffTest {

    @Test
    void recognisesRealSignaturesOnly() {
        assertThat(ImageController.sniff(new byte[] {(byte) 0xFF, (byte) 0xD8, (byte) 0xFF, 0})).isEqualTo("image/jpeg");
        assertThat(ImageController.sniff(new byte[] {(byte) 0x89, 'P', 'N', 'G', 13, 10})).isEqualTo("image/png");
        assertThat(ImageController.sniff("RIFF\0\0\0\0WEBPVP8 ".getBytes(StandardCharsets.ISO_8859_1))).isEqualTo("image/webp");
        assertThat(ImageController.sniff("<svg onload=alert(1)>".getBytes(StandardCharsets.UTF_8))).isNull();
        assertThat(ImageController.sniff(new byte[0])).isNull();
    }
}
