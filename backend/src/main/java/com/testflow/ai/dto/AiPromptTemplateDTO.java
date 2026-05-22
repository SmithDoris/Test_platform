package com.testflow.ai.dto;

import com.testflow.common.core.domain.PageRequest;
import lombok.Data;
import lombok.EqualsAndHashCode;

@Data
@EqualsAndHashCode(callSuper = true)
public class AiPromptTemplateDTO extends PageRequest {
    private Long id;
    private String name;
    private String templateType;
    private String systemPrompt;
    private String userPromptTemplate;
    private String description;
    private String variables;
    private Integer status;
}
