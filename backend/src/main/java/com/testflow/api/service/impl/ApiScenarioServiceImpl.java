package com.testflow.api.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.testflow.api.entity.ApiScenario;
import com.testflow.api.mapper.ApiScenarioMapper;
import com.testflow.api.service.IApiScenarioService;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;

@Service
@RequiredArgsConstructor
public class ApiScenarioServiceImpl extends ServiceImpl<ApiScenarioMapper, ApiScenario> implements IApiScenarioService {

    @Override
    public Page<ApiScenario> listPage(ApiScenario dto) {
        Page<ApiScenario> page = new Page<>(dto.getPageNum(), dto.getPageSize());
        LambdaQueryWrapper<ApiScenario> wrapper = new LambdaQueryWrapper<>();
        if (StringUtils.hasText(dto.getName())) {
            wrapper.like(ApiScenario::getName, dto.getName());
        }
        if (dto.getProjectId() != null) {
            wrapper.eq(ApiScenario::getProjectId, dto.getProjectId());
        }
        wrapper.orderByDesc(ApiScenario::getCreateTime);
        return page(page, wrapper);
    }

    @Override
    public void add(ApiScenario dto) {
        dto.setId(null);
        save(dto);
    }

    @Override
    public void update(ApiScenario dto) {
        updateById(dto);
    }

    @Override
    public void delete(Long id) {
        removeById(id);
    }
}
