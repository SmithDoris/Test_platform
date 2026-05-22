package com.testflow.performance.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.testflow.performance.entity.TestReport;
import org.apache.ibatis.annotations.Mapper;

@Mapper
public interface TestReportMapper extends BaseMapper<TestReport> {
}
