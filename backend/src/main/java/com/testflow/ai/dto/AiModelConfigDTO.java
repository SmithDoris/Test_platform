package com.testflow.ai.dto;

import com.testflow.common.core.domain.PageRequest;
import lombok.Data;
import lombok.EqualsAndHashCode;

@Data
@EqualsAndHashCode(callSuper = true)
public class AiModelConfigDTO extends PageRequest {
    private Long id;
    private String name;
    private String provider;
    private String modelName;
    private String apiKey;
    private String baseUrl;
    private Integer enabled;
    private Integer isDefault;
    private Integer maxTokens;
    private Double temperature;
    private Integer timeoutSeconds;
    private String description;
    private Integer status;
}
