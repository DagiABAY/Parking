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
} from '@mui/material';
import EditRoundedIcon from '@mui/icons-material/EditRounded';
import DeleteOutlineRoundedIcon from '@mui/icons-material/DeleteOutlineRounded';
import TableSkeleton from '../common/TableSkeleton';

const COLUMNS = ['Full Name', 'Phone Number', 'Employee Code', 'Assigned Parking Lot', ''];

function assignedLotLabel(attendant) {
  return attendant.parkingLot?.name || attendant.parkingLotName || '—';
}

export default function AttendantsTable({ attendants, isLoading, onEdit, onDeleteRequest }) {
  return (
    <TableContainer>
      <Table>
        <TableHead>
          <TableRow>
            {COLUMNS.map((col) => (
              <TableCell key={col || 'actions'} sx={{ color: 'text.secondary', fontWeight: 600, fontSize: '0.8rem' }}>
                {col}
              </TableCell>
            ))}
          </TableRow>
        </TableHead>
        <TableBody>
          {isLoading ? (
            <TableSkeleton rows={5} columns={COLUMNS.length} />
          ) : (
            attendants.map((attendant) => (
              <TableRow key={attendant.id} hover>
                <TableCell>
                  <Typography variant="body2" sx={{ fontWeight: 500 }}>
                    {attendant.fullName}
                  </Typography>
                </TableCell>
                <TableCell>
                  <Typography variant="body2" sx={{ fontFamily: '"JetBrains Mono", monospace' }}>
                    {attendant.phoneNumber}
                  </Typography>
                </TableCell>
                <TableCell>
                  <Typography variant="body2" sx={{ fontFamily: '"JetBrains Mono", monospace' }}>
                    {attendant.employeeCode}
                  </Typography>
                </TableCell>
                <TableCell>
                  <Typography variant="body2" color="text.secondary">
                    {assignedLotLabel(attendant)}
                  </Typography>
                </TableCell>
                <TableCell align="right" sx={{ whiteSpace: 'nowrap' }}>
                  <Tooltip title="Edit">
                    <IconButton size="small" onClick={() => onEdit(attendant)} aria-label={`Edit ${attendant.fullName}`}>
                      <EditRoundedIcon fontSize="small" />
                    </IconButton>
                  </Tooltip>
                  <Tooltip title="Delete">
                    <IconButton
                      size="small"
                      onClick={() => onDeleteRequest(attendant)}
                      aria-label={`Delete ${attendant.fullName}`}
                      color="error"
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
