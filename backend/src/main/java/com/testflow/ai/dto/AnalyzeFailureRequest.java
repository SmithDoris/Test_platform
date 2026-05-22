package com.testflow.ai.dto;

import lombok.Data;

@Data
public class AnalyzeFailureRequest {
    private Long caseId;
    private String errorLog;
    private String caseInfo;
}
