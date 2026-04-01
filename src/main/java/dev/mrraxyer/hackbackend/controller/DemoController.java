package dev.mrraxyer.hackbackend.controller;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.Map;

@RestController
@RequestMapping("/api")
@Tag(name = "Demo", description = "Endpoints de prueba para autorizacion")
public class DemoController {

    @GetMapping("/health")
    @Operation(summary = "Healthcheck publico")
    public Map<String, String> health() {
        return Map.of("status", "ok");
    }

    @GetMapping("/me")
    @Operation(summary = "Endpoint protegido para cualquier usuario autenticado")
    public Map<String, String> me() {
        return Map.of("message", "Acceso autenticado correcto");
    }

    @GetMapping("/admin")
    @PreAuthorize("hasRole('ADMIN')")
    @Operation(summary = "Endpoint solo para rol ADMIN")
    public Map<String, String> admin() {
        return Map.of("message", "Acceso ADMIN correcto");
    }
}
