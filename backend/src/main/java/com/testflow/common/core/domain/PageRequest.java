package com.testflow.common.core.domain;

import lombok.Data;
import lombok.EqualsAndHashCode;

@Data
@EqualsAndHashCode(callSuper = true)
public class PageRequest extends BaseEntity {
    private Integer pageNum;
    private Integer pageSize;

    public Integer getPageNum() { return pageNum != null ? pageNum : 1; }
    public Integer getPageSize() { return pageSize != null ? pageSize : 10; }
}
