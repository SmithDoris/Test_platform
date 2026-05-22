package com.testflow.api.controller;

import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.testflow.api.service.ApiExecuteService;
import com.testflow.common.core.domain.Result;
import com.testflow.api.dto.ApiCaseDTO;
import com.testflow.api.service.IApiCaseService;
import lombok.RequiredArgsConstructor;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/case")
@RequiredArgsConstructor
public class ApiCaseController {

    private final IApiCaseService apiCaseService;
    private final ApiExecuteService apiExecuteService;

    @GetMapping("/list")
    public Result<Page> list(ApiCaseDTO dto) {
        return Result.success(apiCaseService.listPage(dto));
    }

    @GetMapping("/{id}")
    public Result<?> getById(@PathVariable Long id) {
        return Result.success(apiCaseService.getById(id));
    }

    @PostMapping
    public Result<?> add(@RequestBody @Validated ApiCaseDTO dto) {
        apiCaseService.add(dto);
        return Result.success();
    }

    @PutMapping
    public Result<?> update(@RequestBody @Validated ApiCaseDTO dto) {
        apiCaseService.update(dto);
        return Result.success();
    }

    @DeleteMapping("/{id}")
    public Result<?> delete(@PathVariable Long id) {
        apiCaseService.delete(id);
        return Result.success();
    }

    @PostMapping("/{id}/run")
    public Result<ApiExecuteService.ApiExecuteResult> run(
            @PathVariable Long id,
            @RequestParam(required = false) Long envId) {
        ApiExecuteService.ApiExecuteResult result = apiExecuteService.executeApiCase(id, envId);
        return Result.success(result);
    }
}
