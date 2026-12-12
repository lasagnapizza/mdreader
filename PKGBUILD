pkgname=mdreader
pkgver=0.2.0
pkgrel=1
pkgdesc="Read-only Markdown viewer for GNOME"
arch=(any)
license=(MIT)
depends=(python python-gobject gtk4 libadwaita webkitgtk-6.0 python-pygments cmark-gfm)

# Local build from this checkout (vendor/ can't be a makepkg source). The AUR
# PKGBUILD in packaging/aur builds from the release tarball instead.
package() {
  make -C "$startdir" DESTDIR="$pkgdir" PREFIX=/usr install
}
