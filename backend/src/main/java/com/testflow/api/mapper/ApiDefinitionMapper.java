package com.testflow.api.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.testflow.api.entity.ApiDefinition;
import org.apache.ibatis.annotations.Mapper;

@Mapper
public interface ApiDefinitionMapper extends BaseMapper<ApiDefinition> {
}
