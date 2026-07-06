package com.api.backend_parking;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.boot.context.properties.EnableConfigurationProperties;

import com.api.backend_parking.security.JwtProperties;

@SpringBootApplication
@EnableConfigurationProperties(JwtProperties.class)
public class BackendParkingApplication {

	public static void main(String[] args) {
		SpringApplication.run(BackendParkingApplication.class, args);
	}

}
