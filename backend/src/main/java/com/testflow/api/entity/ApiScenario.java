package com.testflow.api.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import com.testflow.common.core.domain.BaseEntity;
import lombok.Data;
import lombok.EqualsAndHashCode;

@Data
@EqualsAndHashCode(callSuper = true)
@TableName("api_scenario")
public class ApiScenario extends BaseEntity {
    private String name;
    private Long projectId;
    private String description;
    private String steps;

    private transient Integer pageNum = 1;
    private transient Integer pageSize = 10;
}
