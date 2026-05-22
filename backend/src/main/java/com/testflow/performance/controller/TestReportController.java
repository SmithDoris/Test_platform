package com.testflow.performance.controller;

import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.testflow.common.core.domain.Result;
import com.testflow.performance.dto.TestReportDTO;
import com.testflow.performance.entity.TestReport;
import com.testflow.performance.service.ITestReportService;
import jakarta.servlet.http.HttpServletResponse;
import lombok.RequiredArgsConstructor;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.annotation.*;

import java.io.IOException;

@RestController
@RequestMapping("/performance/report")
@RequiredArgsConstructor
public class TestReportController {

    private final ITestReportService testReportService;

    @GetMapping("/list")
    public Result<Page> list(TestReportDTO dto) {
        return Result.success(testReportService.listPage(dto));
    }

    @GetMapping("/{id}")
    public Result<?> getById(@PathVariable Long id) {
        return Result.success(testReportService.getById(id));
    }

    @PostMapping
    public Result<?> add(@RequestBody @Validated TestReportDTO dto) {
        testReportService.add(dto);
        return Result.success();
    }

    @PostMapping("/generate")
    public Result<?> generateReport(@RequestBody TestReportDTO dto) {
        TestReport report = testReportService.generateReport(
                dto.getProjectId(), dto.getPlanId(), dto.getReportType());
        return Result.success(report);
    }

    @GetMapping("/{id}/export/excel")
    public void exportExcel(@PathVariable Long id, HttpServletResponse response) {
        try {
            byte[] excelData = testReportService.exportToExcel(id);
            response.setContentType("application/vnd.openxmlformats-officedocument.spreadsheetml.sheet");
            response.setHeader("Content-Disposition", "attachment; filename=report_" + id + ".xlsx");
            response.getOutputStream().write(excelData);
            response.getOutputStream().flush();
        } catch (Exception e) {
            throw new RuntimeException("瀵煎嚭澶辫触: " + e.getMessage());
        }
    }
}
