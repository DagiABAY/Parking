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
import QrCode2RoundedIcon from "@mui/icons-material/QrCode2Rounded";

const COLUMNS = [
  "Name",
  "Code",
  "Location",
  "Total",
  "Available",
  "Hourly Rate",
  "",
];

export default function ParkingLotsTable({
  lots,
  isLoading,
  onEdit,
  onDeleteRequest,
  onGenerateQr,
}) {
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
              <TableRow key={lot.id} hover>
                <TableCell>
                  <Typography variant="body2" sx={{ fontWeight: 500 }}>
                    {lot.name}
                  </Typography>
                </TableCell>
                <TableCell>
                  <Typography
                    variant="body2"
                    sx={{ fontFamily: '"JetBrains Mono", monospace' }}
                  >
                    {lot.code}
                  </Typography>
                </TableCell>
                <TableCell>
                  <Typography variant="body2" color="text.secondary">
                    {lot.location}
                  </Typography>
                </TableCell>
                <TableCell>{formatNumber(lot.totalSpaces)}</TableCell>
                <TableCell>{formatNumber(lot.availableSpaces)}</TableCell>
                <TableCell>{formatNumber(lot.hourlyRate)}</TableCell>
                <TableCell align="right" sx={{ whiteSpace: "nowrap" }}>
                  <Tooltip title="Edit">
                    <IconButton size="small" onClick={() => onEdit(lot)}>
                      <EditRoundedIcon fontSize="small" />
                    </IconButton>
                  </Tooltip>

                  <Tooltip title="Generate QR Code">
                    <IconButton
                      size="small"
                      color="primary"
                      onClick={() => onGenerateQr(lot)}
                    >
                      <QrCode2RoundedIcon fontSize="small" />
                    </IconButton>
                  </Tooltip>

                  <Tooltip title="Delete">
                    <IconButton
                      size="small"
                      color="error"
                      onClick={() => onDeleteRequest(lot)}
                    >
                      <DeleteOutlineRoundedIcon fontSize="small" />
                    </IconButton>
                  </Tooltip>
                </TableCell>
              </TableRow>
            ))
          )}
        </TableBody>
      </Table>
    </TableContainer>
  );
}
