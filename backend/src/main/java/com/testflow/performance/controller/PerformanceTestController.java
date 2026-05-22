package com.testflow.performance.controller;

import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.testflow.common.core.domain.Result;
import com.testflow.performance.dto.PerformanceTestDTO;
import com.testflow.performance.dto.TestReportDTO;
import com.testflow.performance.entity.TestReport;
import com.testflow.performance.service.IPerformanceTestService;
import com.testflow.performance.service.ITestReportService;
import com.testflow.performance.service.PerformanceExecuteService;
import lombok.RequiredArgsConstructor;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

@RestController
@RequestMapping("/performance/test")
@RequiredArgsConstructor
public class PerformanceTestController {

    private final IPerformanceTestService performanceTestService;
    private final PerformanceExecuteService performanceExecuteService;
    private final ITestReportService testReportService;

    @GetMapping("/list")
    public Result<Page> list(PerformanceTestDTO dto) {
        return Result.success(performanceTestService.listPage(dto));
    }

    @GetMapping("/{id}")
    public Result<?> getById(@PathVariable Long id) {
        return Result.success(performanceTestService.getById(id));
    }

    @PostMapping
    public Result<?> add(@RequestBody @Validated PerformanceTestDTO dto) {
        performanceTestService.add(dto);
        return Result.success();
    }

    @PutMapping
    public Result<?> update(@RequestBody @Validated PerformanceTestDTO dto) {
        performanceTestService.update(dto);
        return Result.success();
    }

    @DeleteMapping("/{id}")
    public Result<?> delete(@PathVariable Long id) {
        performanceTestService.delete(id);
        return Result.success();
    }

    @PostMapping("/start/{id}")
    public Result<?> start(@PathVariable Long id) {
        TestReport report = performanceExecuteService.executePerformanceTest(id);
        return Result.success(report);
    }

    @PostMapping("/stop/{id}")
    public Result<?> stop(@PathVariable Long id) {
        performanceExecuteService.stopTest(id);
        return Result.success("压测已停止");
    }

    @GetMapping("/status/{id}")
    public Result<Map<String, Object>> getStatus(@PathVariable Long id) {
        return Result.success(performanceExecuteService.getRunningStatus(id));
    }
}
