import { Box, Typography } from '@mui/material';

/**
 * Shown in place of a table/list when there's no data yet, or a search
 * returns nothing. `action` accepts a button/element (e.g. "Add Parking
 * Lot") so the empty state can double as a call to action rather than a
 * dead end.
 */
export default function EmptyState({ icon: Icon, title, description, action }) {
  return (
    <Box
      sx={{
        textAlign: 'center',
        py: 8,
        px: 3,
        display: 'flex',
        flexDirection: 'column',
        alignItems: 'center',
        gap: 1,
      }}
    >
      {Icon && (
        <Box
          sx={{
            width: 48,
            height: 48,
            borderRadius: '50%',
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'center',
            bgcolor: 'action.hover',
            color: 'text.secondary',
            mb: 1,
          }}
        >
          <Icon fontSize="small" />
        </Box>
      )}
      <Typography variant="subtitle1">{title}</Typography>
      {description && (
        <Typography variant="body2" color="text.secondary" sx={{ maxWidth: 360 }}>
          {description}
        </Typography>
      )}
      {action && <Box sx={{ mt: 2 }}>{action}</Box>}
    </Box>
  );
}
