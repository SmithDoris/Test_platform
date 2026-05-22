package com.testflow.test.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.testflow.common.exception.BusinessException;
import com.testflow.test.entity.PlanCase;
import com.testflow.test.entity.TestCase;
import com.testflow.test.mapper.PlanCaseMapper;
import com.testflow.test.service.IPlanCaseService;
import com.testflow.test.service.ITestCaseService;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Service
@RequiredArgsConstructor
public class PlanCaseServiceImpl extends ServiceImpl<PlanCaseMapper, PlanCase> implements IPlanCaseService {

    private final ITestCaseService testCaseService;

    @Override
    @Transactional
    public void addCase(Long planId, List<Long> caseIds) {
        for (Long caseId : caseIds) {
            long count = count(new LambdaQueryWrapper<PlanCase>()
                    .eq(PlanCase::getPlanId, planId)
                    .eq(PlanCase::getCaseId, caseId));
            if (count == 0) {
                PlanCase pc = new PlanCase();
                pc.setPlanId(planId);
                pc.setCaseId(caseId);
                pc.setStatus(0);
                save(pc);
            }
        }
    }

    @Override
    public void removeCase(Long planId, Long caseId) {
        remove(new LambdaQueryWrapper<PlanCase>()
                .eq(PlanCase::getPlanId, planId)
                .eq(PlanCase::getCaseId, caseId));
    }

    @Override
    public void execute(Long planId, Long caseId, Integer status, String remark) {
        PlanCase pc = getOne(new LambdaQueryWrapper<PlanCase>()
                .eq(PlanCase::getPlanId, planId)
                .eq(PlanCase::getCaseId, caseId));
        if (pc == null) {
            throw new BusinessException("计划用例关联不存在");
        }
        pc.setStatus(status);
        pc.setExecutor("admin");
        pc.setExecuteTime(LocalDateTime.now());
        pc.setRemark(remark);
        updateById(pc);
    }

    @Override
    public Map<String, Integer> getStatistics(Long planId) {
        Map<String, Integer> stats = new HashMap<>();
        stats.put("total", (int) count(new LambdaQueryWrapper<PlanCase>().eq(PlanCase::getPlanId, planId)));
        stats.put("pass", (int) count(new LambdaQueryWrapper<PlanCase>()
                .eq(PlanCase::getPlanId, planId).eq(PlanCase::getStatus, 1)));
        stats.put("fail", (int) count(new LambdaQueryWrapper<PlanCase>()
                .eq(PlanCase::getPlanId, planId).eq(PlanCase::getStatus, 2)));
        stats.put("block", (int) count(new LambdaQueryWrapper<PlanCase>()
                .eq(PlanCase::getPlanId, planId).eq(PlanCase::getStatus, 3)));
        stats.put("skip", (int) count(new LambdaQueryWrapper<PlanCase>()
                .eq(PlanCase::getPlanId, planId).eq(PlanCase::getStatus, 4)));
        return stats;
    }
}
