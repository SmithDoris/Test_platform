package com.testflow.api.service;

import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.IService;
import com.testflow.api.dto.ApiCaseDTO;
import com.testflow.api.entity.ApiCase;

public interface IApiCaseService extends IService<ApiCase> {
    Page<ApiCase> listPage(ApiCaseDTO dto);
    void add(ApiCaseDTO dto);
    void update(ApiCaseDTO dto);
    void delete(Long id);
}
