package com.testflow.system.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.testflow.system.entity.Menu;
import org.apache.ibatis.annotations.Mapper;

import java.util.List;

@Mapper
public interface MenuMapper extends BaseMapper<Menu> {
    List<Menu> selectMenuTree();
}
