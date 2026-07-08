package com.api.backend_parking.config;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

import io.swagger.v3.oas.models.OpenAPI;
import io.swagger.v3.oas.models.info.Contact;
import io.swagger.v3.oas.models.info.Info;

@Configuration
public class OpenApiConfig {

    @Bean
    public OpenAPI parkingApi() {

        return new OpenAPI()
                .info(new Info()
                        .title("Smart Parking System API")
                        .version("1.0")
                        .description("""
                                REST API for Smart Parking Management System.

                                Features:
                                • Authentication
                                • Parking Lot Management
                                • Parking Sessions
                                • Driver Management
                                • Attendant Management
                                • Payments
                                """)
                        .contact(new Contact()
                                .name("Dagim")
                                .email("example@email.com")));
    }

}