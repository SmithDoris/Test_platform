package com.testflow.system.dto;

import com.testflow.common.core.domain.PageRequest;
import lombok.Data;
import lombok.EqualsAndHashCode;

@Data
@EqualsAndHashCode(callSuper = true)
public class RoleDTO extends PageRequest {
    private Long id;
    private String name;
    private String code;
    private String description;
    private Integer status;
}
