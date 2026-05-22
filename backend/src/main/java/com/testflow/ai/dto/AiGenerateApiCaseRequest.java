package com.testflow.ai.dto;

import lombok.Data;

@Data
public class AiGenerateApiCaseRequest {
    private Long apiId;
    private String apiDefinition;
    private String scenarioRequirements;
    private Long projectId;
    private Integer maxCases;
}
