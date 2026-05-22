package com.testflow.api.dto;

import com.testflow.common.core.domain.PageRequest;
import lombok.Data;
import lombok.EqualsAndHashCode;

@Data
@EqualsAndHashCode(callSuper = true)
public class MockConfigDTO extends PageRequest {
    private Long id;
    private String name;
    private Long projectId;
    private String path;
    private String method;
    private String responseBody;
    private Integer responseStatus;
    private Integer enabled;
}
