import type { ReactNode } from "react";
import Link from "next/link";

export function Pager({
  page,
  pageCount,
  from,
  to,
  count,
  hrefFor,
}: {
  page: number;
  pageCount: number;
  from: number;
  to: number;
  count: number;
  hrefFor: (page: number) => string;
}) {
  const pages = pageWindow(page, pageCount);
  return (
    <div className="flex items-center justify-between gap-4 border-t border-border px-4 py-3 text-sm">
      <p className="text-muted-foreground">
        Showing {from} to {to} of {count.toLocaleString("en-GB")}
      </p>
      <nav aria-label="Pagination" className="flex items-center gap-1">
        <PageLink href={hrefFor(page - 1)} label="Previous page" disabled={page <= 1}>
          ‹
        </PageLink>
        {pages.map((item, index) =>
          item === "gap" ? (
            <span key={`gap-${index}`} className="px-2 text-muted-foreground">
              …
            </span>
          ) : (
            <PageLink
              key={item}
              href={hrefFor(item)}
              label={`Page ${item}`}
              current={item === page}
            >
              {item}
            </PageLink>
          ),
        )}
        <PageLink href={hrefFor(page + 1)} label="Next page" disabled={page >= pageCount}>
          ›
        </PageLink>
      </nav>
    </div>
  );
}

function PageLink({
  href,
  label,
  disabled,
  current,
  children,
}: {
  href: string;
  label: string;
  disabled?: boolean;
  current?: boolean;
  children: ReactNode;
}) {
  if (disabled) {
    return (
      <span
        aria-disabled="true"
        className="inline-flex size-9 items-center justify-center rounded-lg text-muted-foreground"
      >
        {children}
      </span>
    );
  }
  return (
    <Link
      href={href}
      aria-label={label}
      aria-current={current ? "page" : undefined}
      className={
        current
          ? "inline-flex size-9 items-center justify-center rounded-lg bg-primary font-semibold text-primary-foreground"
          : "inline-flex size-9 items-center justify-center rounded-lg hover:bg-accent"
      }
    >
      {children}
    </Link>
  );
}

function pageWindow(page: number, pageCount: number): Array<number | "gap"> {
  if (pageCount <= 7) {
    return Array.from({ length: pageCount }, (_, index) => index + 1);
  }
  const items: Array<number | "gap"> = [1];
  const start = Math.max(2, page - 1);
  const end = Math.min(pageCount - 1, page + 1);
  if (start > 2) {
    items.push("gap");
  }
  for (let number = start; number <= end; number += 1) {
    items.push(number);
  }
  if (end < pageCount - 1) {
    items.push("gap");
  }
  items.push(pageCount);
  return items;
}
