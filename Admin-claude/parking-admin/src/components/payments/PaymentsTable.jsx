import {
  IconButton,
  Table,
  TableBody,
  TableCell,
  TableContainer,
  TableHead,
  TableRow,
  Tooltip,
  Typography,
} from "@mui/material";

import TableSkeleton from "../common/TableSkeleton";
import { formatNumber } from "../../utils/format";
import { formatDateTime } from "../../utils/format";

const COLUMNS = [
  "Plate Number",
  "Parking Lot Name",
  "Amount",
  "Entry Time",
  "Paid At",
];

export default function PaymentsTable({ payments, isLoading }) {
  return (
    <TableContainer>
      <Table>
        <TableHead>
          <TableRow>
            {COLUMNS.map((col) => (
              <TableCell
                key={col || "actions"}
                sx={{
                  color: "text.secondary",
                  fontWeight: 600,
                  fontSize: "0.8rem",
                }}
              >
                {col}
              </TableCell>
            ))}
          </TableRow>
        </TableHead>
        <TableBody>
          {isLoading ? (
            <TableSkeleton rows={5} columns={COLUMNS.length} />
          ) : payments && payments.length > 0 ? (
            payments.map((payment) => (
              <TableRow key={payment.paymentId} hover>
                <TableCell>
                  <Typography variant="body2" sx={{ fontWeight: 500 }}>
                    {payment.plateNumber}
                  </Typography>
                </TableCell>
                <TableCell>
                  <Typography
                    variant="body2"
                    sx={{ fontFamily: '"JetBrains Mono", monospace' }}
                  >
                    {payment.parkingLotName}
                  </Typography>
                </TableCell>
                <TableCell>
                  <Typography variant="body2" color="text.secondary">
                    {payment.amount}
                  </Typography>
                </TableCell>
                <TableCell>{formatDateTime(payment.entryTime)}</TableCell>
                <TableCell>{formatDateTime(payment.paidAt)}</TableCell>
              </TableRow>
            ))
          ) : (
            <TableRow>
              <TableCell colSpan={COLUMNS.length} align="center" sx={{ py: 3 }}>
                <Typography variant="body2" color="text.secondary">
                  No payments found
                </Typography>
              </TableCell>
            </TableRow>
          )}
        </TableBody>
      </Table>
    </TableContainer>
  );
}
