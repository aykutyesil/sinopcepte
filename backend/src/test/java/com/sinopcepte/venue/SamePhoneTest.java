package com.sinopcepte.venue;

import static org.assertj.core.api.Assertions.assertThat;

import org.junit.jupiter.api.Test;

class SamePhoneTest {

    @Test
    void comparesDigitsIgnoringLeadingZeroAndCountryCode() {
        assertThat(VenueService.samePhone("0368 261 10 10", "+90 (368) 2611010")).isTrue();
        assertThat(VenueService.samePhone("0555 111 22 33", "0368 261 10 10")).isFalse();
        assertThat(VenueService.samePhone("", "")).isFalse();
        assertThat(VenueService.samePhone("0555", null)).isFalse();
    }
}
