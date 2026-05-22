package com.testflow.test.service;

import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.IService;
import com.testflow.test.dto.ModuleDTO;
import com.testflow.test.entity.Module;

import java.util.List;

public interface IModuleService extends IService<Module> {
    Page<Module> listPage(ModuleDTO dto);
    void add(ModuleDTO dto);
    void update(ModuleDTO dto);
    void delete(Long id);
    List<Module> getModuleTree(Long projectId);
}
