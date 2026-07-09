import { Breadcrumbs as MuiBreadcrumbs, Link as MuiLink, Typography } from '@mui/material';
import { Link as RouterLink } from 'react-router-dom';

/**
 * Renders a trail of { label, path? } items. The last item (or any item
 * without a path) renders as plain text; earlier items are links. Kept
 * generic so nested detail pages (e.g. "Parking Lots / Downtown Garage")
 * can push additional crumbs later without changing this component.
 */
export default function Breadcrumbs({ items }) {
  if (!items?.length) return null;

  return (
    <MuiBreadcrumbs sx={{ mb: 2, fontSize: '0.875rem' }}>
      {items.map((item, index) => {
        const isLast = index === items.length - 1;
        if (item.path && !isLast) {
          return (
            <MuiLink
              key={item.path}
              component={RouterLink}
              to={item.path}
              underline="hover"
              color="text.secondary"
              sx={{ fontSize: '0.875rem' }}
            >
              {item.label}
            </MuiLink>
          );
        }
        return (
          <Typography key={item.label} color="text.primary" sx={{ fontSize: '0.875rem', fontWeight: 500 }}>
            {item.label}
          </Typography>
        );
      })}
    </MuiBreadcrumbs>
  );
}
