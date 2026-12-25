package com.nguyenvudev.infrastructure.persistence.repository;

import com.nguyenvudev.domain.model.entity.TicketOrder;
import com.nguyenvudev.domain.repository.OrderDeductionRepository;
import jakarta.persistence.EntityManager;
import jakarta.transaction.Transactional;
import org.springframework.stereotype.Service;

import java.util.Date;
import java.util.regex.Pattern;

@Service
public class OrderDeductionRepositoryImpl implements OrderDeductionRepository {
    private static final Pattern TABLE_SUFFIX = Pattern.compile("\\d{6}");

    private EntityManager entityManager;

    public OrderDeductionRepositoryImpl(EntityManager entityManager) {
        this.entityManager = entityManager;
    }

    @Override
    @Transactional(rollbackOn = Exception.class)
    public int insertOrder(String nTable, TicketOrder ticketOrder){
        if (nTable == null || !TABLE_SUFFIX.matcher(nTable).matches()) {
            throw new IllegalArgumentException("nTable must be a six-digit table suffix, for example 202612");
        }
        if (ticketOrder == null) {
            throw new IllegalArgumentException("ticketOrder must not be null");
        }

        String tableName = "ticket_order_" + nTable;
        String sql = "INSERT INTO " + tableName
                + " (order_number, total_amount, terminal_id, order_date, order_notes, updated_at, created_at)"
                + " VALUES (:orderNumber, :totalAmount, :terminalId, :orderDate, :orderNotes, :updatedAt, :createdAt)";

        Date now = new Date();
        Date orderDate = ticketOrder.getOrderDate() != null ? ticketOrder.getOrderDate() : now;
        Date updatedAt = ticketOrder.getUpdatedAt() != null ? ticketOrder.getUpdatedAt() : now;
        Date createdAt = ticketOrder.getCreatedAt() != null ? ticketOrder.getCreatedAt() : now;

        return entityManager.createNativeQuery(sql)
                .setParameter("orderNumber", ticketOrder.getOrderNumber())
                .setParameter("totalAmount", ticketOrder.getTotalAmount())
                .setParameter("terminalId", ticketOrder.getTerminalId())
                .setParameter("orderDate", orderDate)
                .setParameter("orderNotes", ticketOrder.getOrderNotes())
                .setParameter("updatedAt", updatedAt)
                .setParameter("createdAt", createdAt)
                .executeUpdate();
    }
}
