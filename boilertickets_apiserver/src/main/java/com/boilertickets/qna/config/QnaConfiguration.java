package com.boilertickets.qna.config;

import com.boilertickets.qna.QnaDB;
import com.boilertickets.qna.QnaDBPostgres;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

// Removed import javax.sql.DataSource;

@Configuration
public class QnaConfiguration {

    @Bean
    public QnaDB qnaDB() { // No DataSource parameter
        return new QnaDBPostgres(); // Instantiate with no arguments
    }
}
