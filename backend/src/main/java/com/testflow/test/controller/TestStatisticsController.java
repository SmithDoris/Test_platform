package com.testflow.test.controller;

import com.testflow.common.core.domain.Result;
import com.testflow.test.service.ITestStatisticsService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.Map;

@RestController
@RequestMapping("/test/statistics")
@RequiredArgsConstructor
public class TestStatisticsController {

    private final ITestStatisticsService statisticsService;

    @GetMapping("/dashboard")
    public Result<Map<String, Object>> getDashboardStats() {
        return Result.success(statisticsService.getDashboardStats());
    }
}
