package com.testflow.system.controller;

import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.testflow.common.core.domain.Result;
import com.testflow.system.dto.UserDTO;
import com.testflow.system.service.IUserService;
import lombok.RequiredArgsConstructor;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/system/user")
@RequiredArgsConstructor
public class UserController {

    private final IUserService userService;

    @GetMapping("/list")
    public Result<Page> list(UserDTO dto) {
        return Result.success(userService.listPage(dto));
    }

    @GetMapping("/{id}")
    public Result<?> getById(@PathVariable Long id) {
        return Result.success(userService.getById(id));
    }

    @PostMapping
    public Result<?> add(@RequestBody @Validated UserDTO dto) {
        userService.add(dto);
        return Result.success();
    }

    @PutMapping
    public Result<?> update(@RequestBody @Validated UserDTO dto) {
        userService.update(dto);
        return Result.success();
    }

    @DeleteMapping("/{id}")
    public Result<?> delete(@PathVariable Long id) {
        userService.delete(id);
        return Result.success();
    }

    @PutMapping("/resetPassword/{id}")
    public Result<?> resetPassword(@PathVariable Long id) {
        userService.resetPassword(id);
        return Result.success();
    }
}
