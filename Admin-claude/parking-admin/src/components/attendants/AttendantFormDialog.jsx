import { useEffect, useState } from 'react';
import { useForm } from 'react-hook-form';
import {
  Alert,
  Box,
  Button,
  Dialog,
  DialogActions,
  DialogContent,
  DialogTitle,
  Grid,
  MenuItem,
  TextField,
} from '@mui/material';
import { useParkingLotOptions } from '../../hooks/useParkingLotOptions';

const emptyDefaults = {
  fullName: '',
  phoneNumber: '',
  employeeCode: '',
  parkingLotId: '',
};

/**
 * Shared dialog for both creating and editing an attendant. `attendant`
 * being non-null puts the form in edit mode, same pattern as
 * ParkingLotFormDialog so the two modules stay consistent.
 */
export default function AttendantFormDialog({ open, attendant, onClose, onSubmit }) {
  const isEditMode = Boolean(attendant);
  const [submitError, setSubmitError] = useState(null);
  const { options: parkingLots, isLoading: lotsLoading } = useParkingLotOptions();

  const {
    register,
    handleSubmit,
    reset,
    formState: { errors, isSubmitting },
  } = useForm({ defaultValues: emptyDefaults });

  useEffect(() => {
    if (open) {
      setSubmitError(null);
      reset(
        attendant
          ? {
              fullName: attendant.fullName ?? '',
              phoneNumber: attendant.phoneNumber ?? '',
              employeeCode: attendant.employeeCode ?? '',
              parkingLotId: attendant.parkingLotId ?? attendant.parkingLot?.id ?? '',
            }
          : emptyDefaults
      );
    }
  }, [open, attendant, reset]);

  const submit = async (values) => {
    setSubmitError(null);
    try {
      await onSubmit(values);
    } catch (err) {
      setSubmitError(err.response?.data?.message || 'Failed to save attendant. Please check the fields and try again.');
    }
  };

  return (
    <Dialog open={open} onClose={isSubmitting ? undefined : onClose} maxWidth="sm" fullWidth>
      <DialogTitle sx={{ fontFamily: '"Space Grotesk", sans-serif' }}>
        {isEditMode ? 'Edit Attendant' : 'Add Attendant'}
      </DialogTitle>
      <Box component="form" id="attendant-form" onSubmit={handleSubmit(submit)} noValidate>
        <DialogContent sx={{ pt: 1 }}>
          {submitError && (
            <Alert severity="error" sx={{ mb: 2.5 }} onClose={() => setSubmitError(null)}>
              {submitError}
            </Alert>
          )}

          <Grid container spacing={2}>
            <Grid item xs={12}>
              <TextField
                label="Full Name"
                fullWidth
                error={Boolean(errors.fullName)}
                helperText={errors.fullName?.message}
                {...register('fullName', { required: 'Full name is required' })}
              />
            </Grid>

            <Grid item xs={12} sm={6}>
              <TextField
                label="Phone Number"
                fullWidth
                placeholder="0901234567"
                InputProps={{ sx: { fontFamily: '"JetBrains Mono", monospace' } }}
                error={Boolean(errors.phoneNumber)}
                helperText={errors.phoneNumber?.message}
                {...register('phoneNumber', {
                  required: 'Phone number is required',
                  pattern: { value: /^[0-9+\s-]{8,15}$/, message: 'Enter a valid phone number' },
                })}
              />
            </Grid>
            <Grid item xs={12} sm={6}>
              <TextField
                label="Employee Code"
                fullWidth
                placeholder="EMP-001"
                InputProps={{ sx: { fontFamily: '"JetBrains Mono", monospace' } }}
                error={Boolean(errors.employeeCode)}
                helperText={errors.employeeCode?.message}
                {...register('employeeCode', { required: 'Employee code is required' })}
              />
            </Grid>

            <Grid item xs={12}>
              <TextField
                select
                label="Assigned Parking Lot"
                fullWidth
                defaultValue=""
                disabled={lotsLoading}
                error={Boolean(errors.parkingLotId)}
                helperText={errors.parkingLotId?.message || (lotsLoading ? 'Loading parking lots…' : ' ')}
                {...register('parkingLotId', { required: 'Assign a parking lot' })}
              >
                {parkingLots.map((lot) => (
                  <MenuItem key={lot.id} value={lot.id}>
                    {lot.name} · {lot.code}
                  </MenuItem>
                ))}
              </TextField>
            </Grid>
          </Grid>
        </DialogContent>
        <DialogActions sx={{ px: 3, pb: 2.5 }}>
          <Button onClick={onClose} disabled={isSubmitting} color="inherit">
            Cancel
          </Button>
          <Button type="submit" form="attendant-form" variant="contained" disabled={isSubmitting}>
            {isSubmitting ? 'Saving…' : isEditMode ? 'Save Changes' : 'Add Attendant'}
          </Button>
        </DialogActions>
      </Box>
    </Dialog>
  );
}
