package com.testflow.test.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import com.testflow.common.core.domain.BaseEntity;
import lombok.Data;
import lombok.EqualsAndHashCode;

@Data
@EqualsAndHashCode(callSuper = true)
@TableName("test_project")
public class Project extends BaseEntity {
    private String name;
    private String code;
    private String description;
    private Long organizationId;
    private Integer status;
}
