package com.example.marvel;

import org.springframework.boot.SpringApplication;

public class TestMarvelApplication {

    public static void main(String[] args) {
        SpringApplication.from(MarvelApplication::main).with(TestcontainersConfiguration.class).run(args);
    }

}
