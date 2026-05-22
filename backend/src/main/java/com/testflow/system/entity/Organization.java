package com.testflow.system.entity;

import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableName;
import com.testflow.common.core.domain.BaseEntity;
import lombok.Data;
import lombok.EqualsAndHashCode;

import java.util.ArrayList;
import java.util.List;

@Data
@EqualsAndHashCode(callSuper = true)
@TableName("sys_organization")
public class Organization extends BaseEntity {
    private String name;
    private Long parentId;
    private String leader;
    private String phone;
    private String email;
    private Integer sort;
    private Integer status;
    @TableField(exist = false)
    private List<Organization> children = new ArrayList<>();
}
