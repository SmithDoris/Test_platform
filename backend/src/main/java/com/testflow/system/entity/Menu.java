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
@TableName("sys_menu")
public class Menu extends BaseEntity {
    private String name;
    private Long parentId;
    private String path;
    private String component;
    private Integer menuType;
    private String icon;
    private Integer orderNum;
    private String perms;
    @TableField(exist = false)
    private List<Menu> children = new ArrayList<>();
}
