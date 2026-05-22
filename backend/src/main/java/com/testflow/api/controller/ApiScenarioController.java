package com.testflow.api.controller;

import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.testflow.api.service.ApiExecuteService;
import com.testflow.common.core.domain.Result;
import com.testflow.api.entity.ApiScenario;
import com.testflow.api.service.IApiScenarioService;
import lombok.RequiredArgsConstructor;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/scenario")
@RequiredArgsConstructor
public class ApiScenarioController {

    private final IApiScenarioService scenarioService;
    private final ApiExecuteService apiExecuteService;

    @GetMapping("/list")
    public Result<Page> list(ApiScenario dto) {
        return Result.success(scenarioService.listPage(dto));
    }

    @GetMapping("/{id}")
    public Result<?> getById(@PathVariable Long id) {
        return Result.success(scenarioService.getById(id));
    }

    @PostMapping
    public Result<?> add(@RequestBody @Validated ApiScenario dto) {
        scenarioService.add(dto);
        return Result.success();
    }

    @PutMapping
    public Result<?> update(@RequestBody @Validated ApiScenario dto) {
        scenarioService.update(dto);
        return Result.success();
    }

    @DeleteMapping("/{id}")
    public Result<?> delete(@PathVariable Long id) {
        scenarioService.delete(id);
        return Result.success();
    }

    @PostMapping("/{id}/run")
    public Result<ApiExecuteService.ScenarioExecuteResult> run(
            @PathVariable Long id,
            @RequestParam(required = false) Long envId) {
        ApiExecuteService.ScenarioExecuteResult result = apiExecuteService.executeScenario(id, envId);
        return Result.success(result);
    }
}
