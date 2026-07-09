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
  TextField,
} from '@mui/material';

const emptyDefaults = {
  name: '',
  code: '',
  location: '',
  latitude: '',
  longitude: '',
  totalSpaces: '',
  availableSpaces: '',
  hourlyRate: '',
};

/**
 * Shared dialog for both creating and editing a parking lot. `parkingLot`
 * being non-null puts the form in edit mode: title, submit label and
 * default values all derive from its presence rather than a separate
 * `mode` prop, so there's only one source of truth.
 */
export default function ParkingLotFormDialog({ open, parkingLot, onClose, onSubmit }) {
  const isEditMode = Boolean(parkingLot);
  const [submitError, setSubmitError] = useState(null);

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
        parkingLot
          ? {
              name: parkingLot.name ?? '',
              code: parkingLot.code ?? '',
              location: parkingLot.location ?? '',
              latitude: parkingLot.latitude ?? '',
              longitude: parkingLot.longitude ?? '',
              totalSpaces: parkingLot.totalSpaces ?? '',
              availableSpaces: parkingLot.availableSpaces ?? '',
              hourlyRate: parkingLot.hourlyRate ?? '',
            }
          : emptyDefaults
      );
    }
  }, [open, parkingLot, reset]);

  const submit = async (values) => {
    setSubmitError(null);
    const payload = {
      ...values,
      latitude: values.latitude === '' ? null : Number(values.latitude),
      longitude: values.longitude === '' ? null : Number(values.longitude),
      totalSpaces: Number(values.totalSpaces),
      availableSpaces: Number(values.availableSpaces),
      hourlyRate: Number(values.hourlyRate),
    };
    try {
      await onSubmit(payload);
    } catch (err) {
      setSubmitError(err.response?.data?.message || 'Failed to save parking lot. Please check the fields and try again.');
    }
  };

  return (
    <Dialog open={open} onClose={isSubmitting ? undefined : onClose} maxWidth="sm" fullWidth>
      <DialogTitle sx={{ fontFamily: '"Space Grotesk", sans-serif' }}>
        {isEditMode ? 'Edit Parking Lot' : 'Add Parking Lot'}
      </DialogTitle>
      <Box component="form" id="parking-lot-form" onSubmit={handleSubmit(submit)} noValidate>
        <DialogContent sx={{ pt: 1 }}>
          {submitError && (
            <Alert severity="error" sx={{ mb: 2.5 }} onClose={() => setSubmitError(null)}>
              {submitError}
            </Alert>
          )}

          <Grid container spacing={2}>
            <Grid item xs={12} sm={8}>
              <TextField
                label="Name"
                fullWidth
                error={Boolean(errors.name)}
                helperText={errors.name?.message}
                {...register('name', { required: 'Name is required' })}
              />
            </Grid>
            <Grid item xs={12} sm={4}>
              <TextField
                label="Code"
                fullWidth
                placeholder="LOT-01"
                InputProps={{ sx: { fontFamily: '"JetBrains Mono", monospace' } }}
                error={Boolean(errors.code)}
                helperText={errors.code?.message}
                {...register('code', { required: 'Code is required' })}
              />
            </Grid>

            <Grid item xs={12}>
              <TextField
                label="Location"
                fullWidth
                error={Boolean(errors.location)}
                helperText={errors.location?.message}
                {...register('location', { required: 'Location is required' })}
              />
            </Grid>

            <Grid item xs={6} sm={3}>
              <TextField
                label="Latitude"
                fullWidth
                type="number"
                inputProps={{ step: 'any' }}
                error={Boolean(errors.latitude)}
                helperText={errors.latitude?.message}
                {...register('latitude')}
              />
            </Grid>
            <Grid item xs={6} sm={3}>
              <TextField
                label="Longitude"
                fullWidth
                type="number"
                inputProps={{ step: 'any' }}
                error={Boolean(errors.longitude)}
                helperText={errors.longitude?.message}
                {...register('longitude')}
              />
            </Grid>
            <Grid item xs={6} sm={3}>
              <TextField
                label="Total Spaces"
                fullWidth
                type="number"
                error={Boolean(errors.totalSpaces)}
                helperText={errors.totalSpaces?.message}
                {...register('totalSpaces', {
                  required: 'Required',
                  min: { value: 1, message: 'Min 1' },
                })}
              />
            </Grid>
            <Grid item xs={6} sm={3}>
              <TextField
                label="Available Spaces"
                fullWidth
                type="number"
                error={Boolean(errors.availableSpaces)}
                helperText={errors.availableSpaces?.message}
                {...register('availableSpaces', {
                  required: 'Required',
                  min: { value: 0, message: 'Min 0' },
                })}
              />
            </Grid>

            <Grid item xs={12} sm={6}>
              <TextField
                label="Hourly Rate"
                fullWidth
                type="number"
                inputProps={{ step: '0.01' }}
                error={Boolean(errors.hourlyRate)}
                helperText={errors.hourlyRate?.message}
                {...register('hourlyRate', {
                  required: 'Required',
                  min: { value: 0, message: 'Min 0' },
                })}
              />
            </Grid>
          </Grid>
        </DialogContent>
        <DialogActions sx={{ px: 3, pb: 2.5 }}>
          <Button onClick={onClose} disabled={isSubmitting} color="inherit">
            Cancel
          </Button>
          <Button type="submit" form="parking-lot-form" variant="contained" disabled={isSubmitting}>
            {isSubmitting ? 'Saving…' : isEditMode ? 'Save Changes' : 'Add Parking Lot'}
          </Button>
        </DialogActions>
      </Box>
    </Dialog>
  );
}
