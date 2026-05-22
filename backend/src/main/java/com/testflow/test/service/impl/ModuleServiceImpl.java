package com.testflow.test.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.testflow.common.exception.BusinessException;
import com.testflow.test.dto.ModuleDTO;
import com.testflow.test.entity.Module;
import com.testflow.test.mapper.ModuleMapper;
import com.testflow.test.service.IModuleService;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;

import java.util.List;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class ModuleServiceImpl extends ServiceImpl<ModuleMapper, Module> implements IModuleService {

    @Override
    public Page<Module> listPage(ModuleDTO dto) {
        Page<Module> page = new Page<>(dto.getPageNum(), dto.getPageSize());
        LambdaQueryWrapper<Module> wrapper = new LambdaQueryWrapper<>();
        if (dto.getProjectId() != null) {
            wrapper.eq(Module::getProjectId, dto.getProjectId());
        }
        if (dto.getParentId() != null) {
            wrapper.eq(Module::getParentId, dto.getParentId());
        }
        if (StringUtils.hasText(dto.getName())) {
            wrapper.like(Module::getName, dto.getName());
        }
        wrapper.orderByAsc(Module::getSort);
        return page(page, wrapper);
    }

    @Override
    public void add(ModuleDTO dto) {
        Module module = new Module();
        module.setName(dto.getName());
        module.setProjectId(dto.getProjectId());
        module.setParentId(dto.getParentId() != null ? dto.getParentId() : 0L);
        module.setSort(dto.getSort() != null ? dto.getSort() : 0);
        save(module);
    }

    @Override
    public void update(ModuleDTO dto) {
        Module module = getById(dto.getId());
        if (module == null) {
            throw new BusinessException("模块不存在");
        }
        module.setName(dto.getName());
        module.setParentId(dto.getParentId());
        module.setSort(dto.getSort());
        updateById(module);
    }

    @Override
    public void delete(Long id) {
        removeById(id);
    }

    @Override
    public List<Module> getModuleTree(Long projectId) {
        List<Module> modules = list(new LambdaQueryWrapper<Module>()
                .eq(Module::getProjectId, projectId)
                .orderByAsc(Module::getSort));
        return buildTree(modules, 0L);
    }

    private List<Module> buildTree(List<Module> modules, Long parentId) {
        return modules.stream()
                .filter(m -> m.getParentId().equals(parentId))
                .peek(m -> m.setChildren(buildTree(modules, m.getId())))
                .collect(Collectors.toList());
    }
}
