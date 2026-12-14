package com.sinopcepte.business;

import java.time.Instant;

public record BusinessLeadDto(String id, String venueName, String contactName, String phone, String service,
        String itemId, String note, String status, Instant createdAt) {
}
