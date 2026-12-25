package com.nguyenvudev.application.service.order.impl;

import com.nguyenvudev.application.service.order.TicketOrderApplicationService;
import com.nguyenvudev.application.service.order.cache.StockOrderCacheService;
import com.nguyenvudev.domain.model.entity.TicketOrder;
import com.nguyenvudev.domain.service.OrderDeductionDomainService;
import com.nguyenvudev.domain.service.TicketOrderDomainService;
import jakarta.persistence.LockTimeoutException;
import lombok.extern.slf4j.Slf4j;
import org.hibernate.PessimisticLockException;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.concurrent.ThreadLocalRandom;

@Service
@Slf4j
public class TicketOrderApplicationServiceImpl implements TicketOrderApplicationService {

    private TicketOrderDomainService ticketOrderDomainService;
    private StockOrderCacheService stockOrderCacheService;
    private OrderDeductionDomainService orderDeductionDomainService;

    public TicketOrderApplicationServiceImpl(TicketOrderDomainService ticketOrderDomainService, StockOrderCacheService stockOrderCacheService, OrderDeductionDomainService orderDeductionDomainService) {
        this.ticketOrderDomainService = ticketOrderDomainService;
        this.stockOrderCacheService = stockOrderCacheService;
        this.orderDeductionDomainService = orderDeductionDomainService;
    }

    @Override
    public boolean decreaseStockLevel1(Long ticketId, int quantity) {
        try {
            int stockAvailable = this.ticketOrderDomainService.getStockAvailable(ticketId);
            if (stockAvailable<quantity){
                log.info("Case: stockAvailable < quantity | {}, {}", stockAvailable,quantity);
                return false;
            }
            return this.ticketOrderDomainService.decreaseStockLevel1(ticketId,quantity);
        } catch (PessimisticLockException e) {
            log.warn("Pessmimistic Locking failed for ticket {}", ticketId);
            return false;
        }catch (LockTimeoutException e){
            log.warn("Lock timeout exceed for ticket {}", ticketId);
            return false;
        } catch (Exception e) {
            log.warn("Unexpected error while decrease stock for ticketId = {}", ticketId);
            return false;
        }
    }

    @Override
    public boolean decreaseStockLevel3CAS(Long ticketId, int quantity) {
        try {
            // strong consistency
            // deduct in Cache
            int success =  this.stockOrderCacheService.decreaseStockCacheByLUA(ticketId,quantity);

            if (success == 0) {
                log.info("Case: decreaseStockCache failed: ticketId: {}",ticketId);
                return false;
            }
            // deduct in MySQL
            success = this.ticketOrderDomainService.decreaseStockLevel1(ticketId, quantity) ? 1 : 0;
            if (success == 1){
                int userId = ThreadLocalRandom.current().nextInt(1,10);
                // insert order
                TicketOrder ticketOrder = new TicketOrder();
                ticketOrder.setUserId((long)userId);
                ticketOrder.setOrderNumber("OKX-SGN-"+userId+System.currentTimeMillis()); // format
                ticketOrder.setOrderNotes("Order --> Pending");
                ticketOrder.setTerminalId("OKX-SGN");
                ticketOrder.setTotalAmount((long)quantity*5000);

                // check which table
                String nTable = LocalDate.now().format(DateTimeFormatter.ofPattern("yyyyMM"));
                log.info("current nTable --> | {}", nTable);

                 orderDeductionDomainService.insertOrder(ticketOrder,nTable);
            }
            return true;

        } catch (PessimisticLockException e) {
            log.warn("Pessmimistic Locking failed for ticket {}", ticketId);
            return false;
        }catch (LockTimeoutException e){
            log.warn("Lock timeout exceed for ticket {}", ticketId);
            return false;
        } catch (Exception e) {
            log.warn("Unexpected error while decrease stock for ticketId = {}, {}", ticketId,e.getMessage());
            return false;
        }
    }

}
