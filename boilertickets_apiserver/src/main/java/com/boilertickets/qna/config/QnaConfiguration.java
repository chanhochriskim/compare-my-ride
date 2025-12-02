package com.boilertickets.qna.config;

import com.boilertickets.qna.QnaDB;
import com.boilertickets.qna.QnaDBPostgres;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

@Configuration
public class QnaConfiguration {

    @Bean
    public QnaDB qnaDB() {
        return new QnaDBPostgres();
    }
}
