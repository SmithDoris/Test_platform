package com.testflow.api.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.testflow.api.dto.ApiCaseDTO;
import com.testflow.api.entity.ApiCase;
import com.testflow.api.mapper.ApiCaseMapper;
import com.testflow.api.service.IApiCaseService;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;

@Service
@RequiredArgsConstructor
public class ApiCaseServiceImpl extends ServiceImpl<ApiCaseMapper, ApiCase> implements IApiCaseService {

    @Override
    public Page<ApiCase> listPage(ApiCaseDTO dto) {
        Page<ApiCase> page = new Page<>(dto.getPageNum(), dto.getPageSize());
        LambdaQueryWrapper<ApiCase> wrapper = new LambdaQueryWrapper<>();
        if (dto.getProjectId() != null) {
            wrapper.eq(ApiCase::getProjectId, dto.getProjectId());
        }
        if (dto.getApiId() != null) {
            wrapper.eq(ApiCase::getApiId, dto.getApiId());
        }
        if (StringUtils.hasText(dto.getName())) {
            wrapper.like(ApiCase::getName, dto.getName());
        }
        wrapper.orderByDesc(ApiCase::getCreateTime);
        return page(page, wrapper);
    }

    @Override
    public void add(ApiCaseDTO dto) {
        ApiCase apiCase = new ApiCase();
        apiCase.setName(dto.getName());
        apiCase.setApiId(dto.getApiId());
        apiCase.setProjectId(dto.getProjectId());
        apiCase.setCaseNo("AC" + System.currentTimeMillis());
        apiCase.setRequestHeader(dto.getRequestHeader());
        apiCase.setRequestBody(dto.getRequestBody());
        apiCase.setRequestParams(dto.getRequestParams());
        apiCase.setExpectedStatus(dto.getExpectedStatus() != null ? dto.getExpectedStatus() : 200);
        apiCase.setExpectedResponse(dto.getExpectedResponse());
        save(apiCase);
    }

    @Override
    public void update(ApiCaseDTO dto) {
        ApiCase apiCase = getById(dto.getId());
        apiCase.setName(dto.getName());
        apiCase.setRequestHeader(dto.getRequestHeader());
        apiCase.setRequestBody(dto.getRequestBody());
        apiCase.setRequestParams(dto.getRequestParams());
        apiCase.setExpectedStatus(dto.getExpectedStatus());
        apiCase.setExpectedResponse(dto.getExpectedResponse());
        updateById(apiCase);
    }

    @Override
    public void delete(Long id) {
        removeById(id);
    }
}
