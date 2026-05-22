package com.testflow.system.service;

import com.baomidou.mybatisplus.extension.service.IService;
import com.testflow.system.entity.Menu;
import java.util.List;

public interface IMenuService extends IService<Menu> {
    List<Menu> getMenuTree();
    List<Menu> getUserMenus(String username);
}
