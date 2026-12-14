package com.sinopcepte.business;

import java.util.List;

import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import jakarta.servlet.http.HttpServletRequest;

@RestController
public class BusinessLeadController {

    public record StatusRequest(String status) {
    }

    /** Herkese açık yanıt: başvurunun kendisi geri gönderilmez. */
    public record Received(String id) {
    }

    private final BusinessLeadService leads;

    public BusinessLeadController(BusinessLeadService leads) {
        this.leads = leads;
    }

    @PostMapping("/api/business-leads")
    @ResponseStatus(HttpStatus.CREATED)
    public Received submit(@RequestBody BusinessLeadService.Submit body, HttpServletRequest req) {
        return new Received(leads.submit(body, com.sinopcepte.auth.AuthRateLimits.clientIp(req)).id());
    }

    @GetMapping("/api/admin/business-leads")
    public List<BusinessLeadDto> list() {
        return leads.list();
    }

    @PutMapping("/api/admin/business-leads/{id}")
    public BusinessLeadDto setStatus(@PathVariable("id") String id, @RequestBody StatusRequest req) {
        return leads.setStatus(id, req == null ? null : req.status());
    }
}
