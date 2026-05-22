package com.testflow.test.dto;

import com.testflow.common.core.domain.PageRequest;
import lombok.Data;
import lombok.EqualsAndHashCode;

@Data
@EqualsAndHashCode(callSuper = true)
public class ModuleDTO extends PageRequest {
    private Long id;
    private String name;
    private Long projectId;
    private Long parentId;
    private Integer sort;
}
