package com.testflow.ai.dto;

import lombok.Data;

@Data
public class GenerateTestCaseRequest {
    private String requirement;
    private Long projectId;
    private Long moduleId;
    private String context;
}
