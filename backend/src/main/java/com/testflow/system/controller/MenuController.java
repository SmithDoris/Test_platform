package com.testflow.system.controller;

import com.testflow.common.core.domain.Result;
import com.testflow.system.entity.Menu;
import com.testflow.system.service.IMenuService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/system/menu")
@RequiredArgsConstructor
public class MenuController {

    private final IMenuService menuService;

    @GetMapping("/tree")
    public Result<List<Menu>> getMenuTree() {
        return Result.success(menuService.getMenuTree());
    }

    @GetMapping("/user")
    public Result<List<Menu>> getUserMenus() {
        return Result.success(menuService.getUserMenus("admin"));
    }
}
