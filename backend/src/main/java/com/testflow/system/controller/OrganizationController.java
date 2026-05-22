package com.testflow.system.controller;

import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.testflow.common.core.domain.Result;
import com.testflow.system.dto.OrganizationDTO;
import com.testflow.system.service.IOrganizationService;
import lombok.RequiredArgsConstructor;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/system/organization")
@RequiredArgsConstructor
public class OrganizationController {

    private final IOrganizationService organizationService;

    @GetMapping("/list")
    public Result<Page> list(OrganizationDTO dto) {
        return Result.success(organizationService.listPage(dto));
    }

    @GetMapping("/tree")
    public Result<List> tree() {
        return Result.success(organizationService.getTree());
    }

    @GetMapping("/{id}")
    public Result<?> getById(@PathVariable Long id) {
        return Result.success(organizationService.getById(id));
    }

    @PostMapping
    public Result<?> add(@RequestBody @Validated OrganizationDTO dto) {
        organizationService.add(dto);
        return Result.success();
    }

    @PutMapping
    public Result<?> update(@RequestBody @Validated OrganizationDTO dto) {
        organizationService.update(dto);
        return Result.success();
    }

    @DeleteMapping("/{id}")
    public Result<?> delete(@PathVariable Long id) {
        organizationService.delete(id);
        return Result.success();
    }
}
