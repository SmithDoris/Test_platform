package com.testflow.test.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.testflow.common.exception.BusinessException;
import com.testflow.test.dto.ProjectDTO;
import com.testflow.test.entity.Project;
import com.testflow.test.mapper.ProjectMapper;
import com.testflow.test.service.IProjectService;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;

@Service
@RequiredArgsConstructor
public class ProjectServiceImpl extends ServiceImpl<ProjectMapper, Project> implements IProjectService {

    @Override
    public Page<Project> listPage(ProjectDTO dto) {
        Page<Project> page = new Page<>(dto.getPageNum(), dto.getPageSize());
        LambdaQueryWrapper<Project> wrapper = new LambdaQueryWrapper<>();
        if (StringUtils.hasText(dto.getName())) {
            wrapper.like(Project::getName, dto.getName());
        }
        if (StringUtils.hasText(dto.getCode())) {
            wrapper.eq(Project::getCode, dto.getCode());
        }
        if (dto.getOrganizationId() != null) {
            wrapper.eq(Project::getOrganizationId, dto.getOrganizationId());
        }
        wrapper.orderByDesc(Project::getCreateTime);
        return page(page, wrapper);
    }

    @Override
    public void add(ProjectDTO dto) {
        if (count(new LambdaQueryWrapper<Project>().eq(Project::getCode, dto.getCode())) > 0) {
            throw new BusinessException("项目编码已存在");
        }
        Project project = new Project();
        project.setName(dto.getName());
        project.setCode(dto.getCode());
        project.setDescription(dto.getDescription());
        project.setOrganizationId(dto.getOrganizationId());
        project.setStatus(1);
        save(project);
    }

    @Override
    public void update(ProjectDTO dto) {
        Project project = getById(dto.getId());
        if (project == null) {
            throw new BusinessException("项目不存在");
        }
        project.setName(dto.getName());
        project.setDescription(dto.getDescription());
        project.setOrganizationId(dto.getOrganizationId());
        project.setStatus(dto.getStatus());
        updateById(project);
    }

    @Override
    public void delete(Long id) {
        removeById(id);
    }
}
