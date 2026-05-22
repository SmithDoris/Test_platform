package com.testflow.scheduler.controller;

import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.testflow.common.core.domain.Result;
import com.testflow.scheduler.entity.ScheduleTask;
import com.testflow.scheduler.service.IScheduleTaskService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/scheduler/task")
@RequiredArgsConstructor
@Tag(name = "Scheduler", description = "定时任务管理")
public class SchedulerController {

    private final IScheduleTaskService scheduleTaskService;

    @PostMapping
    @Operation(summary = "创建定时任务")
    public Result<Long> create(@RequestBody ScheduleTask task) {
        scheduleTaskService.createTask(task);
        return Result.success(task.getId());
    }

    @PutMapping("/{id}")
    @Operation(summary = "更新定时任务")
    public Result<Boolean> update(@PathVariable Long id, @RequestBody ScheduleTask task) {
        task.setId(id);
        scheduleTaskService.updateTask(task);
        return Result.success(true);
    }

    @GetMapping("/{id}")
    @Operation(summary = "获取定时任务")
    public Result<ScheduleTask> getById(@PathVariable Long id) {
        return Result.success(scheduleTaskService.getById(id));
    }

    @DeleteMapping("/{id}")
    @Operation(summary = "删除定时任务")
    public Result<Boolean> delete(@PathVariable Long id) {
        scheduleTaskService.deleteTask(id);
        return Result.success(true);
    }

    @GetMapping("/list")
    @Operation(summary = "分页查询定时任务")
    public Result<Page<ScheduleTask>> list(
            @RequestParam(defaultValue = "1") Integer pageNum,
            @RequestParam(defaultValue = "20") Integer pageSize,
            @RequestParam(required = false) Long projectId) {
        Page<ScheduleTask> page = new Page<>(pageNum, pageSize);
        return Result.success(scheduleTaskService.page(page));
    }

    @PostMapping("/{id}/enable")
    @Operation(summary = "启用定时任务")
    public Result<Boolean> enable(@PathVariable Long id) {
        scheduleTaskService.enable(id);
        return Result.success(true);
    }

    @PostMapping("/{id}/disable")
    @Operation(summary = "禁用定时任务")
    public Result<Boolean> disable(@PathVariable Long id) {
        scheduleTaskService.disable(id);
        return Result.success(true);
    }

    @PostMapping("/{id}/trigger")
    @Operation(summary = "立即执行定时任务")
    public Result<Boolean> trigger(@PathVariable Long id) {
        scheduleTaskService.triggerNow(id);
        return Result.success(true);
    }

    @PostMapping("/validate-cron")
    @Operation(summary = "校验Cron表达式")
    public Result<Boolean> validateCron(@RequestParam String cronExpression) {
        scheduleTaskService.validateCron(cronExpression);
        return Result.success(true);
    }
}
