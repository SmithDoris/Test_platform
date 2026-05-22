package com.testflow.system.controller;

import com.testflow.common.core.domain.Result;
import com.testflow.system.service.IAuthService;
import com.testflow.system.vo.LoginVO;
import lombok.RequiredArgsConstructor;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/auth")
@RequiredArgsConstructor
public class AuthController {

    private final IAuthService authService;

    @PostMapping("/login")
    public Result<LoginVO> login(@RequestBody LoginRequest request) {
        LoginVO vo = authService.login(request.getUsername(), request.getPassword());
        return Result.success(vo);
    }

    @GetMapping("/userinfo")
    public Result<?> getUserInfo() {
        return Result.success(authService.getUserInfo());
    }

    @PostMapping("/logout")
    public Result<?> logout() {
        authService.logout();
        return Result.success();
    }
}
