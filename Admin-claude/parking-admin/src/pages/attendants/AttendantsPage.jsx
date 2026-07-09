import { useMemo, useState } from 'react';
import { Alert, Box, Button, Card, InputAdornment, Stack, TextField, Typography } from '@mui/material';
import AddRoundedIcon from '@mui/icons-material/AddRounded';
import SearchRoundedIcon from '@mui/icons-material/SearchRounded';
import BadgeRoundedIcon from '@mui/icons-material/BadgeRounded';
import { useAttendants } from '../../hooks/useAttendants';
import { useSnackbar } from '../../context/SnackbarContext';
import AttendantsTable from '../../components/attendants/AttendantsTable';
import AttendantFormDialog from '../../components/attendants/AttendantFormDialog';
import ConfirmDialog from '../../components/common/ConfirmDialog';
import EmptyState from '../../components/common/EmptyState';

export default function AttendantsPage() {
  const { attendants, isLoading, error, refetch, addAttendant, editAttendant, removeAttendant } = useAttendants();
  const { notifySuccess, notifyError } = useSnackbar();

  const [searchTerm, setSearchTerm] = useState('');
  const [formOpen, setFormOpen] = useState(false);
  const [editingAttendant, setEditingAttendant] = useState(null);
  const [deleteTarget, setDeleteTarget] = useState(null);
  const [isDeleting, setIsDeleting] = useState(false);

  const filteredAttendants = useMemo(() => {
    const term = searchTerm.trim().toLowerCase();
    if (!term) return attendants;
    return attendants.filter(
      (a) =>
        a.fullName?.toLowerCase().includes(term) ||
        a.phoneNumber?.toLowerCase().includes(term) ||
        a.employeeCode?.toLowerCase().includes(term) ||
        (a.parkingLot?.name || a.parkingLotName || '').toLowerCase().includes(term)
    );
  }, [attendants, searchTerm]);

  const openAddDialog = () => {
    setEditingAttendant(null);
    setFormOpen(true);
  };

  const openEditDialog = (attendant) => {
    setEditingAttendant(attendant);
    setFormOpen(true);
  };

  const handleFormSubmit = async (payload) => {
    if (editingAttendant) {
      await editAttendant(editingAttendant.id, payload);
      notifySuccess('Attendant updated.');
    } else {
      await addAttendant(payload);
      notifySuccess('Attendant added.');
    }
    setFormOpen(false);
  };

  const handleDeleteConfirm = async () => {
    setIsDeleting(true);
    try {
      await removeAttendant(deleteTarget.id);
      notifySuccess('Attendant deleted.');
      setDeleteTarget(null);
    } catch (err) {
      notifyError(err.response?.data?.message || 'Failed to delete attendant.');
    } finally {
      setIsDeleting(false);
    }
  };

  const showEmptyState = !isLoading && !error && filteredAttendants.length === 0;

  return (
    <Box>
      <Stack direction={{ xs: 'column', sm: 'row' }} justifyContent="space-between" alignItems={{ sm: 'center' }} spacing={2} sx={{ mb: 3 }}>
        <Box>
          <Typography variant="h4" sx={{ mb: 0.5 }}>
            Attendants
          </Typography>
          <Typography variant="body2" color="text.secondary">
            Manage staff assigned to your parking lots.
          </Typography>
        </Box>
        <Button startIcon={<AddRoundedIcon />} variant="contained" onClick={openAddDialog}>
          Add Attendant
        </Button>
      </Stack>

      <Card variant="outlined">
        <Box sx={{ p: 2.5, borderBottom: '1px solid', borderColor: 'divider' }}>
          <TextField
            placeholder="Search by name, phone, code or lot…"
            value={searchTerm}
            onChange={(e) => setSearchTerm(e.target.value)}
            size="small"
            sx={{ width: { xs: '100%', sm: 320 } }}
            InputProps={{
              startAdornment: (
                <InputAdornment position="start">
                  <SearchRoundedIcon fontSize="small" sx={{ color: 'text.secondary' }} />
                </InputAdornment>
              ),
            }}
          />
        </Box>

        {error && (
          <Alert severity="error" sx={{ m: 2.5 }} action={<Button color="inherit" size="small" onClick={refetch}>Retry</Button>}>
            {error}
          </Alert>
        )}

        {showEmptyState ? (
          <EmptyState
            icon={BadgeRoundedIcon}
            title={searchTerm ? 'No attendants match your search' : 'No attendants yet'}
            description={
              searchTerm
                ? 'Try a different name, phone number or employee code.'
                : 'Add your first attendant and assign them to a parking lot.'
            }
            action={
              !searchTerm && (
                <Button startIcon={<AddRoundedIcon />} variant="contained" onClick={openAddDialog}>
                  Add Attendant
                </Button>
              )
            }
          />
        ) : (
          !error && (
            <AttendantsTable
              attendants={filteredAttendants}
              isLoading={isLoading}
              onEdit={openEditDialog}
              onDeleteRequest={setDeleteTarget}
            />
          )
        )}
      </Card>

      <AttendantFormDialog
        open={formOpen}
        attendant={editingAttendant}
        onClose={() => setFormOpen(false)}
        onSubmit={handleFormSubmit}
      />

      <ConfirmDialog
        open={Boolean(deleteTarget)}
        title="Delete attendant?"
        description={`This will permanently remove "${deleteTarget?.fullName}". This action cannot be undone.`}
        confirmLabel="Delete"
        destructive
        loading={isDeleting}
        onConfirm={handleDeleteConfirm}
        onClose={() => setDeleteTarget(null)}
      />
    </Box>
  );
}
