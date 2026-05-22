package com.testflow.test.service;

import com.baomidou.mybatisplus.extension.service.IService;
import com.testflow.test.entity.PlanCase;

import java.util.List;
import java.util.Map;

public interface IPlanCaseService extends IService<PlanCase> {
    void addCase(Long planId, List<Long> caseIds);
    void removeCase(Long planId, Long caseId);
    void execute(Long planId, Long caseId, Integer status, String remark);
    Map<String, Integer> getStatistics(Long planId);
}
