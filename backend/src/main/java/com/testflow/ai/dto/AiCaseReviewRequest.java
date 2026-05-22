package com.testflow.ai.dto;

import lombok.Data;

@Data
public class AiCaseReviewRequest {
    private String testCases;
    private String requirements;
    private Long projectId;
    private String caseIds;
}
