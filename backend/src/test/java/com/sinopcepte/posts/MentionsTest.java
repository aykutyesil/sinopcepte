package com.sinopcepte.posts;

import static org.assertj.core.api.Assertions.assertThat;

import org.junit.jupiter.api.Test;

class MentionsTest {

    @Test
    void findsHandlesOnceLowercasedAndIgnoresEmails() {
        assertThat(Mentions.extract("@Ali ve @veli. kaleye gel @ali, mail: ben@site.com"))
                .containsExactly("ali", "veli");
    }

    @Test
    void capsAtMaxAndSkipsTooShort() {
        assertThat(Mentions.extract("@ab @aaa @bbb @ccc @ddd @eee @fff")).hasSize(Mentions.MAX).doesNotContain("ab");
        assertThat(Mentions.extract(null)).isEmpty();
    }
}
