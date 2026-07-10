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
  "Parking Lot Name",
  "Total Spaces",
  "Current Occupancy",
  "Occupancy Percentage",
  "Total Sessions",
  "Completed Sessions",
  "Active Sessions",
  "Total Revenue",
];

export default function ReportsTable({ lots, isLoading }) {
  console.log("Rendering SessionsTable with sessions:", lots); // Log the sessions prop for debugging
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
            lots.map((lot) => (
              <TableRow key={lot.parkingLotId} hover>
                <TableCell>
                  <Typography variant="body2" sx={{ fontWeight: 500 }}>
                    {lot.parkingLotName}
                  </Typography>
                </TableCell>
                <TableCell>
                  <Typography
                    variant="body2"
                    sx={{ fontFamily: '"JetBrains Mono", monospace' }}
                  >
                    {lot.totalSpaces}
                  </Typography>
                </TableCell>
                <TableCell>
                  <Typography variant="body2" color="text.secondary">
                    {lot.currentOccupancy}
                  </Typography>
                </TableCell>
                <TableCell>{formatNumber(lot.occupancyPercentage)}</TableCell>
                <TableCell>{formatNumber(lot.totalSessions)}</TableCell>
                <TableCell>{formatNumber(lot.completedSessions)}</TableCell>
                <TableCell>{formatNumber(lot.activeSessions)}</TableCell>
                <TableCell>{formatNumber(lot.totalRevenue)}</TableCell>
              </TableRow>
            ))
          )}
        </TableBody>
      </Table>
    </TableContainer>
  );
}
