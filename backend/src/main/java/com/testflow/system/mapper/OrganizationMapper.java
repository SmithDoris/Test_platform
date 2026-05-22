package com.testflow.system.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.testflow.system.entity.Organization;
import org.apache.ibatis.annotations.Mapper;

@Mapper
public interface OrganizationMapper extends BaseMapper<Organization> {
}
