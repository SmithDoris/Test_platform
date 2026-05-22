package com.testflow.api.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.testflow.api.entity.EnvConfig;
import org.apache.ibatis.annotations.Mapper;

@Mapper
public interface EnvConfigMapper extends BaseMapper<EnvConfig> {
}
