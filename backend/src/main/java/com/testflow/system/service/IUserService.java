package com.testflow.system.service;

import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.IService;
import com.testflow.system.entity.User;
import com.testflow.system.dto.UserDTO;

public interface IUserService extends IService<User> {
    Page<User> listPage(UserDTO dto);
    void add(UserDTO dto);
    void update(UserDTO dto);
    void delete(Long id);
    void resetPassword(Long id);
}
