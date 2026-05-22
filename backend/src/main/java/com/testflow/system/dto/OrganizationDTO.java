package com.testflow.system.dto;

import com.testflow.common.core.domain.PageRequest;
import lombok.Data;
import lombok.EqualsAndHashCode;

@Data
@EqualsAndHashCode(callSuper = true)
public class OrganizationDTO extends PageRequest {
    private Long id;
    private String name;
    private Long parentId;
    private String leader;
    private String phone;
    private String email;
    private Integer sort;
    private Integer status;
}
