package com.testflow.ai.dto;

import lombok.Data;

@Data
public class AiGenerateTestDataRequest {
    private String fieldRules;
    private Integer recordCount;
    private Long projectId;
    private String format;
}
