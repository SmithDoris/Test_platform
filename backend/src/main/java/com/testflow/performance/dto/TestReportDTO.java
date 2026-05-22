package com.testflow.performance.dto;

import com.testflow.common.core.domain.PageRequest;
import lombok.Data;
import lombok.EqualsAndHashCode;

@Data
@EqualsAndHashCode(callSuper = true)
public class TestReportDTO extends PageRequest {
    private Long id;
    private String name;
    private Integer reportType;
    private Long projectId;
    private Long planId;
}
