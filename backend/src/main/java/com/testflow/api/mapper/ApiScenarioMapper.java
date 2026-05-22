package com.testflow.api.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.testflow.api.entity.ApiScenario;
import org.apache.ibatis.annotations.Mapper;

@Mapper
public interface ApiScenarioMapper extends BaseMapper<ApiScenario> {
}
