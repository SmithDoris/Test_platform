package com.testflow.test.service;

import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.IService;
import com.testflow.test.dto.ProjectDTO;
import com.testflow.test.entity.Project;

public interface IProjectService extends IService<Project> {
    Page<Project> listPage(ProjectDTO dto);
    void add(ProjectDTO dto);
    void update(ProjectDTO dto);
    void delete(Long id);
}
