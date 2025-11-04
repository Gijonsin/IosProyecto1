//
//  AppDelegate.h
//  ProyectoConsumoResponsable
//
//  Created by Guest User on 30/10/25.
//

#import <Cocoa/Cocoa.h>

/*
 * ARCHIVO DE CABECERA: AppDelegate
 * ---------------------------------
 * Este archivo define la "estructura" o "plano" de la clase AppDelegate.
 * En Objective-C, los archivos .h son como el "índice de un libro":
 * te dicen qué existe, pero no cómo funciona internamente.
 * 
 * AppDelegate es el "delegado de la aplicación", es decir, el objeto
 * que recibe notificaciones importantes sobre el ciclo de vida de la app
 * (cuando inicia, cuando se cierra, etc.).
 */

@interface AppDelegate : NSObject <NSApplicationDelegate>

/*
 * NSApplicationDelegate
 * ---------------------
 * Es un "protocolo" (como un contrato) que dice:
 * "Este objeto debe responder a eventos de la aplicación".
 * 
 * Por ejemplo:
 * - applicationDidFinishLaunching: cuando la app terminó de cargar.
 * - applicationWillTerminate: cuando el usuario va a cerrar la app.
 * 
 * Es como un "asistente personal" que está pendiente de lo que le pasa a la app.
 */

@end

