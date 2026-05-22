package com.testflow.ai.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import com.testflow.common.core.domain.BaseEntity;
import lombok.Data;
import lombok.EqualsAndHashCode;

@Data
@EqualsAndHashCode(callSuper = true)
@TableName("ai_testdata_record")
public class AiTestdataRecord extends BaseEntity {
    private String name;
    private Long projectId;
    private String fieldRules;
    private String generatedData;
    private Integer recordCount;
    private Integer status;
}
