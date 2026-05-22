package com.testflow.api.dto;

import com.testflow.common.core.domain.PageRequest;
import lombok.Data;
import lombok.EqualsAndHashCode;

@Data
@EqualsAndHashCode(callSuper = true)
public class ApiCaseDTO extends PageRequest {
    private Long id;
    private String name;
    private Long apiId;
    private Long projectId;
    private String caseNo;
    private String requestHeader;
    private String requestBody;
    private String requestParams;
    private Integer expectedStatus;
    private String expectedResponse;
    private String preScript;
    private String postScript;
}
