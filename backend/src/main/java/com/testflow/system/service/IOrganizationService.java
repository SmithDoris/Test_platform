package com.testflow.system.service;

import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.IService;
import com.testflow.system.entity.Organization;
import com.testflow.system.dto.OrganizationDTO;

import java.util.List;

public interface IOrganizationService extends IService<Organization> {
    Page<Organization> listPage(OrganizationDTO dto);
    void add(OrganizationDTO dto);
    void update(OrganizationDTO dto);
    void delete(Long id);
    List<Organization> getTree();
}
