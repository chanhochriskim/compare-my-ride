package com.boilertickets.qna;

public class QnaCreateRequest {
    private String content;

    public QnaCreateRequest() {
    }

    public QnaCreateRequest(String content) {
        this.content = content;
    }

    public String getContent() {
        return content;
    }

    public void setContent(String content) {
        this.content = content;
    }
}
