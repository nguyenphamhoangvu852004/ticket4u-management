package com.nguyenvudev.domain.service.impl;

import com.nguyenvudev.domain.model.entity.TicketOrder;
import com.nguyenvudev.domain.repository.OrderDeductionRepository;
import com.nguyenvudev.domain.service.OrderDeductionDomainService;
import org.springframework.stereotype.Service;

@Service
public class OrderDeductionDomainServiceImpl implements OrderDeductionDomainService {
    private OrderDeductionRepository orderDeductionRepository;

    public OrderDeductionDomainServiceImpl(OrderDeductionRepository orderDeductionRepository) {
        this.orderDeductionRepository = orderDeductionRepository;
    }

    @Override
    public void insertOrder(TicketOrder ticketOrder, String nTable) {
        this.orderDeductionRepository.insertOrder(nTable,ticketOrder);
    }
}
