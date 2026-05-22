package com.testflow.api.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import com.testflow.common.core.domain.BaseEntity;
import lombok.Data;
import lombok.EqualsAndHashCode;

@Data
@EqualsAndHashCode(callSuper = true)
@TableName("api_import_task")
public class ApiImportTask extends BaseEntity {
    private String name;
    private Long projectId;
    private String importType;
    private String sourceContent;
    private String fileName;
    private Integer totalCount;
    private Integer successCount;
    private Integer failCount;
    private String errorDetail;
    private Integer status;
}
