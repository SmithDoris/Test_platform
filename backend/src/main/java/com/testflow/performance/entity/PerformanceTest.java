package com.testflow.performance.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import com.testflow.common.core.domain.BaseEntity;
import lombok.Data;
import lombok.EqualsAndHashCode;

@Data
@EqualsAndHashCode(callSuper = true)
@TableName("performance_test")
public class PerformanceTest extends BaseEntity {
    private String name;
    private Long projectId;
    private String scriptContent;
    private String config;
    private Integer status;
}
