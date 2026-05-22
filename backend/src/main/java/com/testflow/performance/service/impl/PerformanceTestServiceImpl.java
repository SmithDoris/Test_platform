package com.testflow.performance.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.testflow.common.exception.BusinessException;
import com.testflow.performance.dto.PerformanceTestDTO;
import com.testflow.performance.entity.PerformanceTest;
import com.testflow.performance.mapper.PerformanceTestMapper;
import com.testflow.performance.service.IPerformanceTestService;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;

@Service
@RequiredArgsConstructor
public class PerformanceTestServiceImpl extends ServiceImpl<PerformanceTestMapper, PerformanceTest> implements IPerformanceTestService {

    @Override
    public Page<PerformanceTest> listPage(PerformanceTestDTO dto) {
        Page<PerformanceTest> page = new Page<>(dto.getPageNum(), dto.getPageSize());
        LambdaQueryWrapper<PerformanceTest> wrapper = new LambdaQueryWrapper<>();
        if (dto.getProjectId() != null) {
            wrapper.eq(PerformanceTest::getProjectId, dto.getProjectId());
        }
        if (dto.getStatus() != null) {
            wrapper.eq(PerformanceTest::getStatus, dto.getStatus());
        }
        if (StringUtils.hasText(dto.getName())) {
            wrapper.like(PerformanceTest::getName, dto.getName());
        }
        wrapper.orderByDesc(PerformanceTest::getCreateTime);
        return page(page, wrapper);
    }

    @Override
    public void add(PerformanceTestDTO dto) {
        PerformanceTest test = new PerformanceTest();
        test.setName(dto.getName());
        test.setProjectId(dto.getProjectId());
        test.setScriptContent(dto.getScriptContent());
        test.setConfig(dto.getConfig());
        test.setStatus(0);
        save(test);
    }

    @Override
    public void update(PerformanceTestDTO dto) {
        PerformanceTest test = getById(dto.getId());
        if (test == null) {
            throw new BusinessException("性能测试不存在");
        }
        test.setName(dto.getName());
        test.setScriptContent(dto.getScriptContent());
        test.setConfig(dto.getConfig());
        updateById(test);
    }

    @Override
    public void delete(Long id) {
        removeById(id);
    }

    @Override
    public void start(Long id) {
        PerformanceTest test = getById(id);
        if (test == null) {
            throw new BusinessException("性能测试不存在");
        }
        test.setStatus(1);
        updateById(test);
    }

    @Override
    public void stop(Long id) {
        PerformanceTest test = getById(id);
        if (test == null) {
            throw new BusinessException("性能测试不存在");
        }
        test.setStatus(2);
        updateById(test);
    }
}
