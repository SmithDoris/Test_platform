package com.testflow.ai.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import com.testflow.common.core.domain.BaseEntity;
import lombok.Data;
import lombok.EqualsAndHashCode;

import java.math.BigDecimal;

@Data
@EqualsAndHashCode(callSuper = true)
@TableName("ai_case_review")
public class AiCaseReview extends BaseEntity {
    private Long projectId;
    private String caseIds;
    private BigDecimal reviewScore;
    private BigDecimal coverageScore;
    private BigDecimal redundancyScore;
    private String suggestion;
    private String reviewResult;
    private Integer status;
}
