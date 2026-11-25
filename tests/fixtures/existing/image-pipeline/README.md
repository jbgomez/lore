# Image pipeline rework

Working notes for moving product image resizing out of the request path.

Today every product page request can trigger an on-the-fly resize if the
requested size is not cached. Under load that starves the web workers. The
idea is to generate the standard sizes when an image is uploaded and serve
everything else from those.

Rough order of work:

- Figure out which sizes are actually requested (see research/benchmarks.md).
- Build the upload-time generator.
- Backfill existing images.
- Turn off on-the-fly resizing.

Constraints people have raised:

- Storage cost must not more than double.
- The merchandising team needs the 2400px size to stay available for print.

Not decided: whether to keep on-the-fly resizing as a fallback for rare sizes.

The backfill script must only ever be run against the staging bucket until
the storage estimate has been signed off.
