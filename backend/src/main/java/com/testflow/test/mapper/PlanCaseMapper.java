package com.testflow.test.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.testflow.test.entity.PlanCase;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import java.util.List;

@Mapper
public interface PlanCaseMapper extends BaseMapper<PlanCase> {
    List<PlanCase> selectByPlanId(@Param("planId") Long planId);
}
