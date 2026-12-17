<script setup lang="ts">
import AdminLayout from '#core/app/layouts/default.vue'
</script>

<template>
  <div class="admin-theme">
    <AdminLayout>
      <slot />
    </AdminLayout>
    <PtSiteSearch />
  </div>
</template>

<style scoped>
.admin-theme {
  --ui-primary: #b84c0b;
  --ui-bg: #fffaf5;
  --ui-bg-muted: #f5ede5;
  --ui-bg-elevated: #ffffff;
  --ui-bg-accented: #f1e7dd;
  --ui-text: #202833;
  --ui-text-highlighted: #202833;
  --ui-text-toned: #44403c;
  --ui-text-muted: #57534e;
  --ui-text-dimmed: #78716c;
  --ui-border: #e8ded5;
  --ui-border-accented: #d6c9bd;
  --ui-border-muted: #eee5dc;
  --chrome-bg: #ffffff;
  --ui-radius: 0.75rem;
}
.dark .admin-theme {
  --ui-primary: #f58220;
  --ui-bg: #18202a;
  --ui-bg-muted: #202833;
  --ui-bg-elevated: #263240;
  --ui-bg-accented: #354353;
  --ui-text: #f1f5f9;
  --ui-text-highlighted: #ffffff;
  --ui-text-toned: #e2e8f0;
  --ui-text-muted: #cbd5e1;
  --ui-text-dimmed: #94a3b8;
  --ui-border: #354353;
  --ui-border-accented: #526174;
  --ui-border-muted: #2b3948;
  --chrome-bg: #202833;
}
.admin-theme :deep(header) {
  --chrome-bg: #202833;
  --ui-bg: #202833;
  --ui-bg-elevated: #263240;
  --ui-bg-accented: #354353;
  --ui-text: #ffffff;
  --ui-text-highlighted: #ffffff;
  --ui-text-toned: #e2e8f0;
  --ui-text-muted: #cbd5e1;
  --ui-text-dimmed: #94a3b8;
  --ui-border: #354353;
  background: #202833;
  color: #ffffff;
}
.admin-theme :deep(h1), .admin-theme :deep(h2) { letter-spacing: -0.025em; }
.admin-theme :deep(.theme-page-header) {
  --ui-text: #ffffff;
  --ui-text-highlighted: #ffffff;
  --ui-text-toned: #e2e8f0;
  --ui-text-muted: #cbd5e1;
  --ui-text-dimmed: #b8c5d4;
  --ui-bg: #202833;
  --ui-bg-elevated: #263240;
  --ui-bg-accented: #354353;
  --ui-border: #64748b;
  background: #202833;
  color: #ffffff;
  padding: 1.5rem;
  gap: 1.5rem;
}
.admin-theme :deep(.theme-page-header h1) { color: #ffffff; line-height: 1.3; }
.admin-theme :deep(.theme-page-header p) { color: #cbd5e1; line-height: 1.65; margin-top: 0.75rem; }
.admin-theme :deep(.theme-page-header .ring-default) { color: #ffffff; background: transparent; border: 1px solid #94a3b8; box-shadow: none; }
.admin-theme :deep(.theme-page-header .ring-default:hover) { color: #ffffff; background: #354353; border-color: #cbd5e1; }
@media (min-width: 640px) {
  .admin-theme :deep(.theme-page-header) { padding: 2rem; }
}
.admin-theme :deep(header.sticky > div:first-child > a) {
  position: relative;
  display: block;
  width: 120px;
  height: 38px;
  flex-shrink: 0;
  font-size: 0;
}
.admin-theme :deep(header.sticky > div:first-child > a::before),
.admin-theme :deep(header.sticky > div:first-child > a::after) {
  content: '';
  position: absolute;
  inset: 0;
  background: url('/prayer-tools-logo.png') center / contain no-repeat;
}
.admin-theme :deep(header.sticky > div:first-child > a::before) { clip-path: inset(0 69% 0 0); }
.admin-theme :deep(header.sticky > div:first-child > a::after) { clip-path: inset(0 0 0 31%); filter: brightness(0) invert(1); }
/* On a phone the top bar fits its buttons: a smaller logo, and the site switcher's name truncates. */
@media (max-width: 479px) {
  .admin-theme :deep(header.sticky > div:first-child > a) { width: 96px; }
}
.admin-theme :deep(header.sticky > div:first-child > button[aria-haspopup]) { min-width: 0; }
/* Navigation sidebars only: outside the page content, or a SidebarPanel inside it. */
.admin-theme :deep(:is(aside:not(main aside), main aside[class~='bg-(--chrome-bg)'])) {
  --chrome-bg: #202833;
  --ui-bg: #202833;
  --ui-bg-muted: #2b3745;
  --ui-bg-elevated: #354353;
  --ui-bg-accented: #354353;
  --ui-text: #e2e8f0;
  --ui-text-highlighted: #ffffff;
  --ui-text-toned: #e2e8f0;
  --ui-text-muted: #cbd5e1;
  --ui-text-dimmed: #94a3b8;
  --ui-border: #354353;
  --ui-primary: #ffad66;
  background: #202833;
  color: #e2e8f0;
}
.admin-theme :deep(:is(aside:not(main aside), main aside[class~='bg-(--chrome-bg)']) a:hover) { background-color: #354353; color: #ffffff; }
.admin-theme :deep(:is(aside:not(main aside), main aside[class~='bg-(--chrome-bg)']) a[aria-current='page']),
.admin-theme :deep(:is(aside:not(main aside), main aside[class~='bg-(--chrome-bg)']) a[data-active='true']) { background-color: #3f332d; color: #ffad66; }
.admin-theme :deep(label[data-slot='item']) { border-radius: 0.85rem; cursor: pointer; }
.admin-theme :deep(label[data-slot='item']:has([disabled])),
.admin-theme :deep(label[data-slot='item']:has([aria-disabled='true'])) { cursor: not-allowed; }
.admin-theme :deep(label[data-slot='item']:has([data-state='checked'])) { background: #fff0e3; border-color: #f58220; }
.admin-theme :deep(label[data-slot='item']:has([data-state='checked']) [data-slot='label']) { color: #202833; }
.admin-theme :deep(label[data-slot='item']:has([data-state='checked']) [data-slot='description']) { color: #57534e; }
.dark .admin-theme :deep(label[data-slot='item']:has([data-state='checked'])) { background: #3e3028; border-color: #ffad66; }
.dark .admin-theme :deep(label[data-slot='item']:has([data-state='checked']) [data-slot='label']) { color: #fff2e7; }
.dark .admin-theme :deep(label[data-slot='item']:has([data-state='checked']) [data-slot='description']) { color: #d8c4b5; }
.dark .admin-theme :deep([class*='bg-[#fff0e3]']) { background-color: #3e3028; color: #ffad66; }
.dark .admin-theme :deep([class*='text-[#a94300]']) { color: #ffad66; }
</style>
