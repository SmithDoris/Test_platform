package com.testflow.performance.dto;

import com.testflow.common.core.domain.PageRequest;
import lombok.Data;
import lombok.EqualsAndHashCode;

@Data
@EqualsAndHashCode(callSuper = true)
public class PerformanceTestDTO extends PageRequest {
    private Long id;
    private String name;
    private Long projectId;
    private String scriptContent;
    private String config;
    private Integer status;
}
