package com.testflow.test.dto;

import com.testflow.common.core.domain.PageRequest;
import lombok.Data;
import lombok.EqualsAndHashCode;

@Data
@EqualsAndHashCode(callSuper = true)
public class ProjectDTO extends PageRequest {
    private Long id;
    private String name;
    private String code;
    private String description;
    private Long organizationId;
    private Integer status;
}
