package com.testflow.performance.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.testflow.performance.entity.PerformanceTest;
import org.apache.ibatis.annotations.Mapper;

@Mapper
public interface PerformanceTestMapper extends BaseMapper<PerformanceTest> {
}
