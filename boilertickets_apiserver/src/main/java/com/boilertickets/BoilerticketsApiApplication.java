package com.boilertickets;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import com.boilertickets.auth.api.LoginApi;

@SpringBootApplication
public class BoilerticketsApiApplication {

	public static void main(String[] args) {
		SpringApplication.run(BoilerticketsApiApplication.class, args);
	}

}
