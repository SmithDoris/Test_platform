package com.testflow.test.controller;

import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.testflow.common.core.domain.Result;
import com.testflow.test.dto.ModuleDTO;
import com.testflow.test.service.IModuleService;
import lombok.RequiredArgsConstructor;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/test/module")
@RequiredArgsConstructor
public class ModuleController {

    private final IModuleService moduleService;

    @GetMapping("/list")
    public Result<Page> list(ModuleDTO dto) {
        return Result.success(moduleService.listPage(dto));
    }

    @GetMapping("/tree")
    public Result<List> getModuleTree(@RequestParam Long projectId) {
        return Result.success(moduleService.getModuleTree(projectId));
    }

    @GetMapping("/{id}")
    public Result<?> getById(@PathVariable Long id) {
        return Result.success(moduleService.getById(id));
    }

    @PostMapping
    public Result<?> add(@RequestBody @Validated ModuleDTO dto) {
        moduleService.add(dto);
        return Result.success();
    }

    @PutMapping
    public Result<?> update(@RequestBody @Validated ModuleDTO dto) {
        moduleService.update(dto);
        return Result.success();
    }

    @DeleteMapping("/{id}")
    public Result<?> delete(@PathVariable Long id) {
        moduleService.delete(id);
        return Result.success();
    }
}
