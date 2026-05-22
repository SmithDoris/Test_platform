package com.testflow.ai.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import com.testflow.common.core.domain.BaseEntity;
import lombok.Data;
import lombok.EqualsAndHashCode;

@Data
@EqualsAndHashCode(callSuper = true)
@TableName("ai_model_config")
public class AiModelConfig extends BaseEntity {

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

    private String extraConfig;

    private String description;

    private Integer status;

    private Integer tenantId;
}
