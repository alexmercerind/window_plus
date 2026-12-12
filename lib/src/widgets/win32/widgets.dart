// ignore_for_file: prefer_const_constructors_in_immutables

import 'package:flutter/widgets.dart';
import 'package:win32/win32.dart';

import 'package:window_plus/src/common.dart';
import 'package:window_plus/src/window_plus.dart';
import 'package:window_plus/src/widgets/win32/utils.dart';
import 'package:window_plus/src/widgets/win32/icons.dart';

class WindowCaptionArea extends StatelessWidget {
  final Widget? child;
  final double? width;
  final double? height;

  WindowCaptionArea({
    super.key,
    this.child,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onPanStart: (e) {
        assert(WindowPlus.instance.handle > 0);
        PostMessage(
          WindowPlus.instance.hwnd,
          WM_CAPTIONAREA,
          const WPARAM(0),
          const LPARAM(0),
        );
      },
      onDoubleTap: () {
        assert(WindowPlus.instance.handle > 0);
        if (IsZoomed(WindowPlus.instance.hwnd)) {
          WindowPlus.instance.restore();
        } else {
          WindowPlus.instance.maximize();
        }
      },
      child: Container(
        color: const Color(0x00000000),
        width: width,
        height: height,
        child: child,
      ),
    );
  }
}

class WindowButton extends StatelessWidget {
  final WindowButtonBuilder? builder;
  final WindowButtonIconBuilder? iconBuilder;
  final WindowButtonColors colors;
  final bool animate;
  final EdgeInsets? padding;
  final VoidCallback? onPressed;

  WindowButton({
    super.key,
    required this.colors,
    this.builder,
    this.iconBuilder,
    this.padding,
    this.onPressed,
    this.animate = false,
  });

  Color getBackgroundColor(MouseState state) {
    if (state.isMouseDown) return colors.mouseDown;
    if (state.isMouseOver) return colors.mouseOver;
    return colors.normal;
  }

  Color getIconColor(MouseState state) {
    if (state.isMouseDown) return colors.iconMouseDown;
    if (state.isMouseOver) return colors.iconMouseOver;
    return colors.iconNormal;
  }

  @override
  Widget build(BuildContext context) {
    return MouseStateBuilder(
      builder: (context, state) {
        final button = WindowButtonContext(
          state: state,
          context: context,
          backgroundColor: getBackgroundColor(state),
          iconColor: getIconColor(state),
        );
        final icon = iconBuilder?.call(button) ?? Container();
        final borderSize = WindowPlus.instance.captionPadding;
        double defaultPadding = (WindowPlus.instance.captionHeight - borderSize) / 3 - (borderSize / 2);
        final fadeOutColor = getBackgroundColor(MouseState()..isMouseOver = true).withValues(alpha: 0.0);
        final padding = this.padding ?? EdgeInsets.all(defaultPadding);
        final child = Padding(
          padding: padding,
          child: icon,
        );
        return AnimatedContainer(
          curve: Curves.easeOut,
          duration: Duration(
            milliseconds: state.isMouseOver ? (animate ? 100 : 0) : (animate ? 200 : 0),
          ),
          color: button.backgroundColor ?? fadeOutColor,
          width: WindowPlus.instance.captionButtonSize.width,
          height: WindowPlus.instance.captionButtonSize.height,
          child: child,
        );
      },
      onPressed: onPressed,
    );
  }
}

class WindowMinimizeButton extends StatelessWidget {
  final WindowButtonColors? colors;
  final VoidCallback? onPressed;
  final bool animate;

  WindowMinimizeButton({
    super.key,
    this.colors,
    this.onPressed,
    this.animate = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = this.colors ??
        WindowButtonColors(
          iconNormal: MediaQuery.of(context).platformBrightness == Brightness.dark ? const Color(0xFFFFFFFF) : const Color(0xFF000000),
          iconMouseDown: MediaQuery.of(context).platformBrightness == Brightness.dark ? const Color(0xFFFFFFFF) : const Color(0xFF000000),
          iconMouseOver: MediaQuery.of(context).platformBrightness == Brightness.dark ? const Color(0xFFFFFFFF) : const Color(0xFF000000),
          normal: const Color(0x00000000),
          mouseOver: MediaQuery.of(context).platformBrightness == Brightness.dark ? const Color(0xFFFFFFFF).withValues(alpha: 0.04) : const Color(0xFF000000).withValues(alpha: 0.04),
          mouseDown: MediaQuery.of(context).platformBrightness == Brightness.dark ? const Color(0xFFFFFFFF).withValues(alpha: 0.08) : const Color(0xFF000000).withValues(alpha: 0.08),
        );
    return WindowButton(
      key: key,
      colors: colors,
      animate: animate,
      iconBuilder: (buttonContext) => MinimizeIcon(
        color: buttonContext.iconColor,
      ),
      onPressed: onPressed ?? WindowPlus.instance.minimize,
    );
  }
}

class WindowMaximizeButton extends StatelessWidget {
  final WindowButtonColors? colors;
  final VoidCallback? onPressed;
  final bool animate;

  const WindowMaximizeButton({
    super.key,
    this.colors,
    this.onPressed,
    this.animate = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = this.colors ??
        WindowButtonColors(
          iconNormal: MediaQuery.of(context).platformBrightness == Brightness.dark ? const Color(0xFFFFFFFF) : const Color(0xFF000000),
          iconMouseDown: MediaQuery.of(context).platformBrightness == Brightness.dark ? const Color(0xFFFFFFFF) : const Color(0xFF000000),
          iconMouseOver: MediaQuery.of(context).platformBrightness == Brightness.dark ? const Color(0xFFFFFFFF) : const Color(0xFF000000),
          normal: const Color(0x00000000),
          mouseOver: MediaQuery.of(context).platformBrightness == Brightness.dark ? const Color(0xFFFFFFFF).withValues(alpha: 0.04) : const Color(0xFF000000).withValues(alpha: 0.04),
          mouseDown: MediaQuery.of(context).platformBrightness == Brightness.dark ? const Color(0xFFFFFFFF).withValues(alpha: 0.08) : const Color(0xFF000000).withValues(alpha: 0.08),
        );
    return WindowButton(
      key: key,
      colors: colors,
      animate: animate,
      iconBuilder: (buttonContext) => MaximizeIcon(
        color: buttonContext.iconColor,
      ),
      onPressed: onPressed ?? WindowPlus.instance.maximize,
    );
  }
}

class WindowRestoreButton extends StatelessWidget {
  final WindowButtonColors? colors;
  final VoidCallback? onPressed;
  final bool animate;

  const WindowRestoreButton({
    super.key,
    this.colors,
    this.onPressed,
    this.animate = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = this.colors ??
        WindowButtonColors(
          iconNormal: MediaQuery.of(context).platformBrightness == Brightness.dark ? const Color(0xFFFFFFFF) : const Color(0xFF000000),
          iconMouseDown: MediaQuery.of(context).platformBrightness == Brightness.dark ? const Color(0xFFFFFFFF) : const Color(0xFF000000),
          iconMouseOver: MediaQuery.of(context).platformBrightness == Brightness.dark ? const Color(0xFFFFFFFF) : const Color(0xFF000000),
          normal: const Color(0x00000000),
          mouseOver: MediaQuery.of(context).platformBrightness == Brightness.dark ? const Color(0xFFFFFFFF).withValues(alpha: 0.04) : const Color(0xFF000000).withValues(alpha: 0.04),
          mouseDown: MediaQuery.of(context).platformBrightness == Brightness.dark ? const Color(0xFFFFFFFF).withValues(alpha: 0.08) : const Color(0xFF000000).withValues(alpha: 0.08),
        );
    return WindowButton(
      key: key,
      colors: colors,
      animate: animate,
      iconBuilder: (buttonContext) => RestoreIcon(
        color: buttonContext.iconColor,
      ),
      onPressed: onPressed ?? WindowPlus.instance.restore,
    );
  }
}

class WindowCloseButton extends StatelessWidget {
  final WindowButtonColors? colors;
  final VoidCallback? onPressed;
  final bool animate;

  WindowCloseButton({
    super.key,
    this.colors,
    this.onPressed,
    this.animate = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = this.colors ??
        WindowButtonColors(
          iconNormal: MediaQuery.of(context).platformBrightness == Brightness.dark ? const Color(0xFFFFFFFF) : const Color(0xFF000000),
          iconMouseDown: const Color(0xFFFFFFFF),
          iconMouseOver: const Color(0xFFFFFFFF),
          normal: const Color(0x00000000),
          mouseOver: const Color(0xFFC42B1C),
          mouseDown: const Color(0xFFC83F31),
        );
    return WindowButton(
      key: key,
      colors: colors,
      animate: animate,
      iconBuilder: (buttonContext) => CloseIcon(
        color: buttonContext.iconColor,
      ),
      onPressed: onPressed ?? WindowPlus.instance.close,
    );
  }
}

class WindowRestoreMaximizeButton extends StatelessWidget {
  final WindowButtonColors? colors;
  final VoidCallback? onPressed;
  final bool animate;

  WindowRestoreMaximizeButton({
    super.key,
    this.colors,
    this.onPressed,
    this.animate = false,
  });

  @override
  Widget build(BuildContext context) {
    return IsZoomed(WindowPlus.instance.hwnd)
        ? WindowRestoreButton(
            colors: colors,
            onPressed: onPressed,
            animate: animate,
          )
        : WindowMaximizeButton(
            colors: colors,
            onPressed: onPressed,
            animate: animate,
          );
  }
}

class MouseStateBuilder extends StatefulWidget {
  final MouseStateBuilderCallback builder;
  final VoidCallback? onPressed;
  const MouseStateBuilder({
    super.key,
    required this.builder,
    required this.onPressed,
  });
  @override
  MouseStateBuilderState createState() => MouseStateBuilderState();
}

class MouseStateBuilderState extends State<MouseStateBuilder> {
  final MouseState state = MouseState();

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (e) {
        setState(() {
          state.isMouseOver = true;
        });
      },
      onExit: (e) {
        setState(() {
          state.isMouseOver = false;
        });
      },
      child: GestureDetector(
        onTapDown: (_) {
          setState(() {
            state.isMouseDown = true;
          });
        },
        onTapCancel: () {
          setState(() {
            state.isMouseDown = false;
          });
        },
        onTap: () {
          setState(() {
            state.isMouseDown = false;
            state.isMouseOver = false;
          });
          WidgetsBinding.instance.addPostFrameCallback(
            (_) {
              widget.onPressed?.call();
            },
          );
        },
        onTapUp: (_) {},
        child: widget.builder(
          context,
          state,
        ),
      ),
    );
  }
}

class WindowCaption extends StatelessWidget {
  final Widget? child;
  final Brightness? brightness;
  WindowCaption({
    super.key,
    this.child,
    this.brightness,
  });

  @override
  Widget build(BuildContext context) {
    if (!WindowPlus.instance.enableCustomFrame) {
      return const SizedBox.shrink();
    }
    return FutureBuilder<bool>(
      future: WindowPlus.instance.fullscreen,
      builder: (context, snapshot) {
        return snapshot.data == true
            ? SizedBox(
                width: double.infinity,
                height: WindowPlus.instance.captionHeight,
              )
            : SizedBox(
                width: double.infinity,
                height: WindowPlus.instance.captionHeight,
                child: MediaQuery(
                  data: MediaQuery.of(context).copyWith(platformBrightness: brightness),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(child: WindowCaptionArea(height: WindowPlus.instance.captionHeight, child: child)),
                      WindowMinimizeButton(),
                      WindowRestoreMaximizeButton(),
                      WindowCloseButton(),
                    ],
                  ),
                ),
              );
      },
    );
  }
}
