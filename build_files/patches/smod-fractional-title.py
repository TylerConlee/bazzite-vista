#!/usr/bin/env python3
"""SMOD draws window titles into a QLabel pixmap and stretches it to the
output scale, which smears text at fractional scales (e.g. 75%). At
non-1.0 scales, draw the caption directly with QPainter instead."""
import sys, pathlib

p = pathlib.Path(sys.argv[1]) / "kdecoration" / "smoddecoration.cpp"
s = p.read_text()

old = """            QPixmap text_pixmap = label.grab();
            captionRect.moveTo(captionRect.x() * scale, captionRect.y() * scale);
            captionRect.setWidth(captionRect.width() * scale);
            captionRect.setHeight(captionRect.height() * scale);
            // painter->fillRect(captionRect, Qt::red);
            captionRect = ALIGN(captionRect, scale);
            painter->drawPixmap(captionRect, text_pixmap, text_pixmap.rect().toRectF());

            if (invertText) {
                painter->setOpacity(0.7);
                painter->drawPixmap(captionRect, text_pixmap, text_pixmap.rect().toRectF());
                painter->setOpacity(1.0);
            }"""

new = """            if (qFuzzyCompare(scale, 1.0)) {
                QPixmap text_pixmap = label.grab();
                captionRect.moveTo(captionRect.x() * scale, captionRect.y() * scale);
                captionRect.setWidth(captionRect.width() * scale);
                captionRect.setHeight(captionRect.height() * scale);
                captionRect = ALIGN(captionRect, scale);
                painter->drawPixmap(captionRect, text_pixmap, text_pixmap.rect().toRectF());

                if (invertText) {
                    painter->setOpacity(0.7);
                    painter->drawPixmap(captionRect, text_pixmap, text_pixmap.rect().toRectF());
                    painter->setOpacity(1.0);
                }
            } else {
                // bazzite-vista: fractional scale -> draw text at device resolution
                captionRect.moveTo(captionRect.x() * scale, captionRect.y() * scale);
                captionRect.setWidth(captionRect.width() * scale);
                captionRect.setHeight(captionRect.height() * scale);
                captionRect = ALIGN(captionRect, scale);
                const int align = int(label.alignment() & Qt::AlignHorizontal_Mask) | Qt::AlignVCenter | Qt::TextSingleLine;
                painter->setFont(font);
                painter->setPen(textColor);
                painter->drawText(captionRect, align, label.text());

                if (invertText) {
                    painter->setOpacity(0.7);
                    painter->drawText(captionRect, align, label.text());
                    painter->setOpacity(1.0);
                }
            }"""

if old not in s:
    print("WARNING: smod fractional-title patch no longer applies; upstream changed paintTitleBar", file=sys.stderr)
    sys.exit(0)
p.write_text(s.replace(old, new, 1))
print("applied smod fractional-title patch")
