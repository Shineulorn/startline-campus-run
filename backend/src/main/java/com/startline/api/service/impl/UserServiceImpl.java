package com.startline.api.service.impl;

import com.startline.api.dao.UserDao;
import com.startline.api.dao.impl.UserDaoImpl;
import com.startline.api.entity.User;
import com.startline.api.service.UserService;

/**
 * 用户业务实现，后续登录、审核等业务在此扩展。
 */
public class UserServiceImpl implements UserService {

    private final UserDao userDao = new UserDaoImpl();

    @Override
    public User findByUsername(String username) {
        if (username == null || username.isBlank()) {
            return null;
        }
        return userDao.findByUsername(username.trim());
    }
}
