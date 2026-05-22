package com.testflow.ai.dto;

import lombok.Data;

@Data
public class AiCodeReviewRequest {
    private String code;
    private String context;
    private String language;
    private Long projectId;
}
