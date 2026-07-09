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
import EditRoundedIcon from "@mui/icons-material/EditRounded";
import DeleteOutlineRoundedIcon from "@mui/icons-material/DeleteOutlineRounded";
import TableSkeleton from "../common/TableSkeleton";
import { formatNumber } from "../../utils/format";
import { formatDateTime } from "../../utils/format";

const COLUMNS = [
  "Plate Number",
  "Driver Name",
  "Driver Phone Number",
  "Entry Time",
  "Exit Time",
  "Calculated Fee",
  "Status",
];

export default function SessionsTable({ sessions, isLoading }) {
  console.log("Rendering SessionsTable with sessions:", sessions); // Log the sessions prop for debugging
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
          ) : (
            sessions.map((session) => (
              <TableRow key={session.id} hover>
                <TableCell>
                  <Typography variant="body2" sx={{ fontWeight: 500 }}>
                    {session.plateNumber}
                  </Typography>
                </TableCell>
                <TableCell>
                  <Typography
                    variant="body2"
                    sx={{ fontFamily: '"JetBrains Mono", monospace' }}
                  >
                    {session.driverName}
                  </Typography>
                </TableCell>
                <TableCell>
                  <Typography variant="body2" color="text.secondary">
                    {session.driverPhoneNumber}
                  </Typography>
                </TableCell>
                <TableCell>{formatDateTime(session.entryTime)}</TableCell>
                <TableCell>{formatDateTime(session.exitTime)}</TableCell>
                <TableCell>{formatNumber(session.calculatedFee)}</TableCell>
                <TableCell>{session.status}</TableCell>
              </TableRow>
            ))
          )}
        </TableBody>
      </Table>
    </TableContainer>
  );
}
