package com.testflow.ai.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import com.testflow.common.core.domain.BaseEntity;
import lombok.Data;
import lombok.EqualsAndHashCode;

@Data
@EqualsAndHashCode(callSuper = true)
@TableName("ai_prompt_template")
public class AiPromptTemplate extends BaseEntity {
    private String name;
    private String templateType;
    private String systemPrompt;
    private String userPromptTemplate;
    private String description;
    private String variables;
    private Integer status;
}
