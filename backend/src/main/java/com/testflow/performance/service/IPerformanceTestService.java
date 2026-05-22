package com.testflow.performance.service;

import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.IService;
import com.testflow.performance.dto.PerformanceTestDTO;
import com.testflow.performance.entity.PerformanceTest;

public interface IPerformanceTestService extends IService<PerformanceTest> {
    Page<PerformanceTest> listPage(PerformanceTestDTO dto);
    void add(PerformanceTestDTO dto);
    void update(PerformanceTestDTO dto);
    void delete(Long id);
    void start(Long id);
    void stop(Long id);
}
