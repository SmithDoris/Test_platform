package com.testflow.performance.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.testflow.performance.dto.TestReportDTO;
import com.testflow.performance.entity.TestReport;
import com.testflow.performance.mapper.TestReportMapper;
import com.testflow.performance.service.ITestReportService;
import com.testflow.test.service.IPlanCaseService;
import lombok.RequiredArgsConstructor;
import org.apache.poi.ss.usermodel.*;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;
import org.springframework.stereotype.Service;

import java.io.ByteArrayOutputStream;
import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.Map;

@Service
@RequiredArgsConstructor
public class TestReportServiceImpl extends ServiceImpl<TestReportMapper, TestReport> implements ITestReportService {

    private final IPlanCaseService planCaseService;

    @Override
    public Page<TestReport> listPage(TestReportDTO dto) {
        Page<TestReport> page = new Page<>(dto.getPageNum(), dto.getPageSize());
        LambdaQueryWrapper<TestReport> wrapper = new LambdaQueryWrapper<>();
        if (dto.getProjectId() != null) {
            wrapper.eq(TestReport::getProjectId, dto.getProjectId());
        }
        if (dto.getReportType() != null) {
            wrapper.eq(TestReport::getTestType, dto.getReportType());
        }
        wrapper.orderByDesc(TestReport::getCreateTime);
        return page(page, wrapper);
    }

    @Override
    public void add(TestReportDTO dto) {
        TestReport report = new TestReport();
        report.setName(dto.getName());
        report.setProjectId(dto.getProjectId());
        report.setPlanId(dto.getPlanId());
        report.setTestType(dto.getReportType() != null ? String.valueOf(dto.getReportType()) : "FUNCTIONAL");
        report.setStartTime(LocalDateTime.now());
        save(report);
    }

    @Override
    public TestReport generateReport(Long projectId, Long planId, Integer reportType) {
        TestReport report = new TestReport();
        report.setName("测试报告_" + System.currentTimeMillis());
        report.setTestType(reportType != null ? String.valueOf(reportType) : "FUNCTIONAL");
        report.setProjectId(projectId);
        report.setPlanId(planId);
        report.setStartTime(LocalDateTime.now());

        if (planId != null) {
            Map<String, Integer> stats = planCaseService.getStatistics(planId);
            int total = stats.getOrDefault("total", 0);
            int pass = stats.getOrDefault("pass", 0);
            int fail = stats.getOrDefault("fail", 0);

            report.setTotalCount(total);
            report.setPassCount(pass);
            report.setFailCount(fail);
            report.setPassRate(total > 0 ? BigDecimal.valueOf(100.0 * pass / total) : BigDecimal.ZERO);
        }

        report.setEndTime(LocalDateTime.now());
        save(report);
        return report;
    }

    @Override
    public byte[] exportToExcel(Long reportId) {
        TestReport report = getById(reportId);
        if (report == null) {
            throw new RuntimeException("报告不存在");
        }

        try (Workbook workbook = new XSSFWorkbook()) {
            Sheet sheet = workbook.createSheet("测试报告");

            CellStyle headerStyle = workbook.createCellStyle();
            Font headerFont = workbook.createFont();
            headerFont.setBold(true);
            headerStyle.setFont(headerFont);
            headerStyle.setFillForegroundColor(IndexedColors.GREY_25_PERCENT.getIndex());
            headerStyle.setFillPattern(FillPatternType.SOLID_FOREGROUND);

            int rowIdx = 0;

            Row titleRow = sheet.createRow(rowIdx++);
            Cell titleCell = titleRow.createCell(0);
            titleCell.setCellValue("TestFlow 测试报告");
            titleCell.setCellStyle(headerStyle);

            String[] labels = {"报告名称", "测试类型", "项目ID", "总用例数", "通过数", "失败数", "通过率",
                    "开始时间", "结束时间", "平均响应时间", "TPS"};
            Object[] values = {report.getName(), report.getTestType(), report.getProjectId(),
                    report.getTotalCount(), report.getPassCount(), report.getFailCount(),
                    report.getPassRate() != null ? report.getPassRate().toString() + "%" : "-",
                    report.getStartTime(), report.getEndTime(),
                    report.getAvgResponseTime() != null ? report.getAvgResponseTime() + "ms" : "-",
                    report.getTps() != null ? report.getTps().toString() : "-"};

            for (int i = 0; i < labels.length; i++) {
                Row row = sheet.createRow(rowIdx++);
                row.createCell(0).setCellValue(labels[i]);
                Cell valCell = row.createCell(1);
                if (values[i] != null) {
                    valCell.setCellValue(values[i].toString());
                }
            }

            for (int i = 0; i < 2; i++) {
                sheet.autoSizeColumn(i);
            }

            ByteArrayOutputStream baos = new ByteArrayOutputStream();
            workbook.write(baos);
            return baos.toByteArray();
        } catch (Exception e) {
            throw new RuntimeException("导出Excel失败: " + e.getMessage());
        }
    }
}
